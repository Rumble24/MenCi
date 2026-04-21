//
//  DMVoiceModel.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/6.
//

import UIKit
import HandyJSON

class DMVoiceTypeModel: DMBaseCommonModel {
    var name: String?
    var parentId: Int?
    var ancestors: String?
    var orderNum: Int?
    var img: String?
    
    var sceneVoiceType: String?
    
    // 选择语音的分类列表
    var children: [DMVoiceTypeModel]?
    
    // 模式详情
    var tscene: DMDeviceSceneModel?
    // 最后一个是创建
    var isCreate:Bool?
}

class DMVoiceTypeListModel: DMBaseModel {
    var data: [DMVoiceTypeModel]?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
    }
}

class DMVoiceModel: DMBaseCommonModel {
    var voiceTypeId: String?
    var name: String?
    var primaryName: String?
    var path: String?
    var duration: Int?
    var frequency: String?
    
    //
    var isSelected = false
}

class DMVoiceListModel: DMBaseModel {
    var data: [DMVoiceModel]?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
    }
}
