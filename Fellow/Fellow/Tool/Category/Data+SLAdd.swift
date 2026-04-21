//
//  NSData+SLAdd.swift
//  StarLive
//
//  Created by 王立朋 on 2021/2/20.
//

import Foundation
import CommonCrypto

extension Data {
    func imageDataBase64String() -> String? {
        let resultBase64String = "data:image/png;base64," + self.base64EncodedString()
        return resultBase64String
    }
    
    
    /// 字符串转字典
    func toDictionary() -> [String : Any] {
        var result = [String : Any]()
        guard !self.isEmpty else { return result }
        if let dic = try? JSONSerialization.jsonObject(with: self,
                           options: []) as? [String : Any] {
            result = dic
        }
        return result
    }
    
    func MD5() -> Data {
        let da = Data.init(count: Int(CC_MD5_DIGEST_LENGTH))
        let unsafe = [UInt8](self)
        return da.withUnsafeBytes { (bytes) -> Data in
            let b = bytes.baseAddress!.bindMemory(to: UInt8.self, capacity: 4).predecessor()
            let mb = UnsafeMutablePointer(mutating: b)
            CC_MD5(unsafe, CC_LONG(count),mb)
            return da
        }
    }

    /// 原生md5
    func MD5ToString() -> String {
        var digest = [UInt8](repeating: 0, count: Int(CC_MD5_DIGEST_LENGTH))
        _ = self.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) in
            return CC_MD5(bytes.baseAddress, CC_LONG(self.count), &digest)
        }
        return digest.map { String(format: "%02x", $0) }.joined()
    }
//
//    func MD5Encrypy() -> String {
//        guard self.count > 0 else {
//            fatalError("md5加密无效的字符串")
//        }
//        let cCharArray = self.cString(using: .utf8)
//        var uint8Array = [UInt8](repeating: 0, count: Int(CC_MD5_DIGEST_LENGTH))
//        CC_MD5(cCharArray, CC_LONG(cCharArray!.count - 1), &uint8Array)
//        let data = Data(bytes: &uint8Array, count: Int(CC_MD5_DIGEST_LENGTH))
//        let base64String = data.base64EncodedString()
//        return base64String
//    }
}
