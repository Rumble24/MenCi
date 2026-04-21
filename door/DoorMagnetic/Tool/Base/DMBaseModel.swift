//
//  DMBaseModel.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/1.
//

import UIKit
import HandyJSON

class DMBaseModel: HandyJSON {
    required init() {}
     
    /// 200 成功
    var code:Int64?
    var msg:String?
    
    /// 自定义
    var success: Bool?

    /// 映射
    func mapping(mapper: HelpingMapper) {
    }
    
    func didFinishMapping() {
        self.success = self.code == 200
    }
}


