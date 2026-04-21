//
//  DMBaseCommonModel.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/6.
//

import UIKit
import HandyJSON

class DMBaseCommonModel: DMBaseModel {
    var searchValue: String?
    var createBy: String?
    var createTime: String?
    var updateBy: String?
    var updateTime: String?
    
    var remark: String?
    var id: Int?
    
    var languageType: String?
    var status: String?
}
