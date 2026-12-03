// Reads AirPods head motion and prints one JSON line per sample to stdout.
import Foundation
import CoreMotion

// Sends each line as a UDP packet to the Node relay on 127.0.0.1:41234
setvbuf(stdout, nil, _IOLBF, 0)
let sock = socket(AF_INET, SOCK_DGRAM, 0)
var addr = sockaddr_in()
addr.sin_family = sa_family_t(AF_INET)
addr.sin_port = in_port_t(41234).bigEndian
addr.sin_addr.s_addr = inet_addr("127.0.0.1")
func emit(_ s: String) {
    print(s)
    s.withCString { p in
        withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                _ = sendto(sock, p, strlen(p), 0, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
    }
}

final class Delegate: NSObject, CMHeadphoneMotionManagerDelegate {
    func headphoneMotionManagerDidConnect(_ manager: CMHeadphoneMotionManager) { emit(#"{"status":"connected"}"#) }
    func headphoneMotionManagerDidDisconnect(_ manager: CMHeadphoneMotionManager) { emit(#"{"status":"disconnected"}"#) }
}

let manager = CMHeadphoneMotionManager()
let delegate = Delegate()
manager.delegate = delegate

emit(#"{"status":"auth \#(CMHeadphoneMotionManager.authorizationStatus().rawValue)"}"#)
guard manager.isDeviceMotionAvailable else {
    emit(#"{"status":"unavailable"}"#)
    exit(1)
}

manager.startDeviceMotionUpdates(to: OperationQueue()) { motion, error in
    if let error { emit(#"{"status":"error: \#(error.localizedDescription)"}"#); return }
    guard let m = motion else { return }
    let a = m.attitude, g = m.userAcceleration, w = m.rotationRate
    // s: 0 = default/fused, 1 = left bud, 2 = right bud
    emit(String(format: #"{"s":%d,"y":%.4f,"p":%.4f,"r":%.4f,"ax":%.3f,"ay":%.3f,"az":%.3f,"wx":%.3f,"wy":%.3f,"wz":%.3f}"#,
                m.sensorLocation.rawValue, a.yaw, a.pitch, a.roll, g.x, g.y, g.z, w.x, w.y, w.z))
}
emit(#"{"status":"started"}"#)

RunLoop.main.run()
