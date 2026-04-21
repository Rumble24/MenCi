//
//  DMNetManager.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/1.
//

import UIKit
import Alamofire
import MobileCoreServices
import HandyJSON

class DMNetManager: NSObject {
    
    static let shared = DMNetManager()
    
    // 公共参数
    /// 调用登陆接口
    func commonParam() -> [String:Any] {
        return [
            "system_type" : UIDevice.current.systemName,
            "system_model": UIDevice.current.systemModelName, // 手机型号
            "system_version" : UIDevice.current.systemVersion,// 手机系统版本号
            "app_version" : DMAppManager.shared.appVersion(), // app版本号
            "language_code": getLanguageCode()
        ]
    }
    
    func commonHeaders() -> [String:String] {
        if isBlank(str: DMAccountManager.shared.token) {
            return [
                "Accept-Language": getLanguageCode()
            ]
        }
        return [
            "Authorization" : "Bearer " + DMAccountManager.shared.token!,
            "Accept-Language": getLanguageCode()
        ]
    }
    
    func get(_ url: String,
             params: [String: Any]?,
             success: @escaping ([String: Any]?) -> Void,
             failure: @escaping (Error) -> Void) {
        var headers: [HTTPHeader] = []
        for (name,value) in commonHeaders() {
            headers.append(HTTPHeader(name: name, value: value))
        }
        // 在request的header中，Content-Type作用是告诉服务端，客户端提交的内容类型是什么格式的：
        headers.append(HTTPHeader.contentType("application/json; charset=utf-8"))
        
        var pa = commonParam()
        if params != nil {
            for (k,v) in params! {
                pa[k] = v
            }
        }
        
        AF.request(DMDomin + url, method: .get, parameters: commonParam(), headers: HTTPHeaders(headers))
            .response(completionHandler: { res in
                switch res.result {
                case .failure(let error):
                    failure(error)
                    break
                case .success(let data):
                    if let data = data, let dic = try? JSONSerialization.jsonObject(with: data,
                                                                                    options: .mutableContainers) as? [String : Any] {
                        print("url: \(url) " + " params: " + (pa.toJsonString() ?? "nil") + " response - " + (String(data: data, encoding: .utf8) ?? "error"))
                        if let code = dic["code"] as? Int {
                            if code == 401 {
                                self.loseLogin()
                            }
//                            let msg = dic["msg"] as? String
//                            if code == 500 && msg == nil {
//                                IDToast.id_show(msg: "Server Error 500")
//                            }
                        }
                        success(dic)
                    } else {
                        success(nil)
                    }
                    break
                }
            })
    }
    
    func post(_ url: String,
              params: [String: Any]?,
              success: @escaping ([String: Any]?) -> Void,
              failure: @escaping (Error) -> Void) {
        var headers: [HTTPHeader] = []
        for (name,value) in commonHeaders() {
            headers.append(HTTPHeader(name: name, value: value))
        }
        // 在request的header中，Content-Type作用是告诉服务端，客户端提交的内容类型是什么格式的：
        headers.append(HTTPHeader.contentType("application/json; charset=utf-8"))
        
        var pa = commonParam()
        if params != nil {
            for (k,v) in params! {
                pa[k] = v
            }
        }
        
        AF.request(DMDomin + url, method: .post, parameters: pa,
                   encoding: JSONEncoding.default,
                   headers: HTTPHeaders(headers))
            .response(completionHandler: { res in
                switch res.result {
                case .failure(let error):
                    failure(error)
                    break
                case .success(let data):
                    if let data = data, let dic = try? JSONSerialization.jsonObject(with: data,
                                                                                    options: .mutableContainers) as? [String : Any] {
                        print("url: \(url) " + " params: " + (pa.toJsonString() ?? "nil") + " response - " + (String(data: data, encoding: .utf8) ?? "error"))
                        if let code = dic["code"] as? Int {
                            if code == 401 {
                                self.loseLogin()
                            }
//                            if code == 500 {
//                                if let msg = dic["msg"] as? String {
//                                    IDToast.id_show(msg: "\(msg) 500")
//                                } else {
//                                    IDToast.id_show(msg: "Server Error 500")
//                                }
//                            }
                        }
                        success(dic)
                    } else {
                        success(nil)
                    }
                    break
                }
            })
    }
    
    func upload(images: [UIImage],
                success: @escaping ([String: Any]?) -> Void,
                failure: @escaping (Error) -> Void) {
        var headers: [HTTPHeader] = []
        for (name,value) in commonHeaders() {
            headers.append(HTTPHeader(name: name, value: value))
        }
        AF.upload(multipartFormData: { multiPart in
            for (index,image) in images.enumerated() {
                if let data = image.jpegData(compressionQuality: 0.3) {
                    print("multipartFormData \(index)")
                    multiPart.append(data, withName: "file", fileName: "file_\(index).jpeg", mimeType: "image/jpeg")
                }
            }
        }, to: DMDomin + postUploadFile, method: .post, headers: HTTPHeaders(headers))
            .uploadProgress(queue: .main, closure: { progress in
                //Current upload progress of file
                print("Upload Progress: \(progress.fractionCompleted)")
            })
            .response(completionHandler: { res in
                switch res.result {
                case .failure(let error):
                    failure(error)
                    break
                case .success(let data):
                    if let data = data, let dic = try? JSONSerialization.jsonObject(with: data,
                                                                                    options: .mutableContainers) as? [String : Any] {
                        print("url: \(postUploadFile) " + " response - " + (String(data: data, encoding: .utf8) ?? "error"))
                        if let code = dic["code"] as? Int {
                            if code == 401 {
                                self.loseLogin()
                            }
                            if code == 500 {
                                if let msg = dic["msg"] as? String {
                                    IDToast.id_show(msg: "\(msg) 500")
                                } else {
                                    IDToast.id_show(msg: "Server Error 500")
                                }
                            }
                        }
                        success(dic)
                    } else {
                        success(nil)
                    }
                    break
                }
            })
    }
    
    func upload(cafUrl: URL?,
                success: @escaping (DMUploadFileModel?) -> Void,
                failure: @escaping (Error) -> Void) {
        guard let cafUrl = cafUrl else { return }
        
        let mp3Path = convertCafToMp3(cafUrl: cafUrl)
        
        let mp3Url = URL(fileURLWithPath: mp3Path)

        guard let data = try? Data(contentsOf: mp3Url) else { return }
                
        var headers: [HTTPHeader] = []
        for (name,value) in commonHeaders() {
            headers.append(HTTPHeader(name: name, value: value))
        }
        AF.upload(multipartFormData: { multiPart in
            multiPart.append(data, withName: "file", fileName: "file.mp3", mimeType: "audio/mpeg")
        }, to: DMDomin + postUploadFile, method: .post, headers: HTTPHeaders(headers))
            .uploadProgress(queue: .main, closure: { progress in
                //Current upload progress of file
                print("Upload Progress: \(progress.fractionCompleted)")
            })
            .response(completionHandler: { res in
                switch res.result {
                case .failure(let error):
                    failure(error)
                    break
                case .success(let data):
                    if let data = data, let dic = try? JSONSerialization.jsonObject(with: data,
                                                                                    options: .mutableContainers) as? [String : Any] {
                        print("url: \(postUploadFile) " + " response - " + (String(data: data, encoding: .utf8) ?? "error"))
                        
                        if let model = DMUploadFileModel.deserialize(from: dic) {
                            success(model)
                        } else {
                            success(nil)
                        }
                    } else {
                        success(nil)
                    }
                    break
                }
            })
    }
    
    func convertCafToMp3(cafUrl: URL) -> String {
        let audioPath = cafUrl.relativePath
        let mp3Path = audioPath.replacingOccurrences(of: "caf", with: "mp3")
//        ConvertMp3().audioPCMtoMP3(audioPath, mp3File: mp3Path)
//        print("caf源文件:\(audioPath)")
//        print("mp3文件:\(mp3Path)")
        return mp3Path
    }
    
    //根据后缀获取对应的Mime-Type
    func mimeType(pathExtension: String) -> String {
        if let uti = UTTypeCreatePreferredIdentifierForTag(kUTTagClassFilenameExtension,pathExtension as NSString,nil)?.takeRetainedValue() {
            if let mimetype = UTTypeCopyPreferredTagWithClass(uti, kUTTagClassMIMEType)?.takeRetainedValue() {
                return mimetype as String
            }
        }
        //文件资源类型如果不知道，传万能类型application/octet-stream，服务器会自动解析文件类
        return "application/octet-stream"
    }
    
    func loseLogin() {
        DMAppManager.shared.switchRootViewController(isLogin: false)
        DMAccountManager.shared.clearLoginData()
    }
}


/*
 {
     "msg":"操作成功",
     "code":200,
     "data":{
         "fileName":"/profile/upload/2023/12/19/20231219230423A001.mp3",
         "newFileName":"20231219230423A001.mp3",
         "originalFilename":"file.mp3"
     }
 }
 */
class DMUploadFileModel: DMBaseModel {
    
    var fileName: String?
    var newFileName: String?
    var originalFilename: String?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
        mapper <<< self.fileName <-- "data.fileName"
        mapper <<< self.newFileName <-- "data.newFileName"
        mapper <<< self.originalFilename <-- "data.originalFilename"
    }
}
