//
//  DMAboutModel.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/16.
//

import UIKit
import HandyJSON

class DMFileModel: DMBaseCommonModel {
    var itemName:String?
    var itemDesc:String?
    var itemContent:String?
    var path:String?
}

class DMAboutModel: DMBaseModel {
    
    var data: DMFileModel?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
    }
}



class DMFirmwareModel: DMBaseModel {
    
    var versionNumber: String?
    var introduce: String?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
        mapper <<< self.versionNumber <-- "data.versionNumber"
        mapper <<< self.introduce <-- "data.introduce"
    }
}
