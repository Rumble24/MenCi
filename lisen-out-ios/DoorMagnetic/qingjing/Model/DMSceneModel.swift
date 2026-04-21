//
//  DMSceneModel.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/12.
//

import UIKit
import HandyJSON

class DMWeekdayModel: NSObject {
    var index: Int?
    
    var isChoose: Bool = false
}

class DMSceneDeviceModel: HandyJSON {
    required init() {}

    var name: String?
    var equipmentid: Int32?
}

class DMSceneDevicesModel: DMBaseModel {
    var data: [DMSceneDeviceModel]?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
    }
}
