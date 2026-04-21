//
//  DMLoginModel.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/5.
//

import UIKit
import HandyJSON

class DMLoginModel: DMBaseModel {
    var token: String?
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
        mapper <<< self.token <-- "data.token"
    }
}

class DMCodeModel: DMBaseModel {
    var uuid: String?
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
        mapper <<< self.uuid <-- "data.uuid"
    }
}

class DMCaptchaImageModel: DMBaseModel {
    var img: String?
    var uuid: String?
    var captchaOnOff: Bool?
    
    var captchaImage: UIImage?
    
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
        mapper <<< self.img <-- "data.img"
        mapper <<< self.uuid <-- "data.uuid"
        mapper <<< self.captchaOnOff <-- "data.captchaOnOff"
        mapper <<< self.captchaImage <-- "data.captchaImage"
    }
    
    override func didFinishMapping() {
        super.didFinishMapping()
        guard let img = self.img else {
            return
        }
        // 将 base64的图片字符串转化成Data
        let imageData = Data(base64Encoded: img)
        guard let imageData = imageData else {
            return
        }
        self.captchaImage = UIImage(data: imageData)
    }
}

class DMUserModel: HandyJSON {
    required init() {}

    var dept: DMUserDeptRoleModel?
    var roles: [DMUserDeptRoleModel]?
    
    var roleIds: [String]?
    var postIds: [String]?

    var roleId: String?
    var openid: String?
    var admin: Bool?

    var searchValue: String?
    var createBy: String?
    var createTime: String?
    var updateBy: String?
    var updateTime: String?

    var remark: String?
    var userId: Int?
    var deptId: Int?
    
    var userName: String?
    var nickName: String?
    var email: String?
    var phonenumber: String?
    var sex: String?
    var avatar: String?
    var password: String?
    var status: String?
    var delFlag: String?
    var loginIp: String?
    var loginDate: String?
    
    var params: [String: Any]?
}


class DMUserDeptRoleModel: HandyJSON {
    required init() {}

    var searchValue: String?
    var createBy: String?
    var createTime: String?
    var updateBy: String?
    var updateTime: String?
    
    var remark: String?
    var deptId: Int?
    var parentId: Int?

    var ancestors: String?
    var deptName: String?
    var orderNum: Int?

    var leader: String?
    var phone: String?
    var email: String?
    var status: String?
    var delFlag: String?
    var parentName: String?
    
    var params: [String: Any]?
    var children: [String]?
}

class DMUserInfoModel: DMBaseModel {
    var permissions: [String]?
    var roles: [String]?
    var user: DMUserModel?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
        mapper <<< self.user <-- "data.user"
    }
}

