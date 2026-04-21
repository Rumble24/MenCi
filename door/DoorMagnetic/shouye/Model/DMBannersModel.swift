//
//  DMBannerModel.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/6.
//

import UIKit
import HandyJSON

/*
 "searchValue": null,
 "createBy": "",
 "createTime": "2022-11-15 16:36:02",
 "updateBy": "",
 "updateTime": "2023-11-29 14:14:37",
 
 "remark": "",
 "params": {},
 "id": 5,                                                            // 轮播图id
 "bannerTitle": "图1",                                               // 轮播图名称
 "bannerUrl": "0",
 "bannerImg": "/profile/upload/2023/02/01/20230201114514A021.jpg",   // 轮播图
 "languageType": "cn"
 */
class DMBannerModel: HandyJSON {
    required init() {}

    var searchValue: String?
    var createBy: String?
    var createTime: String?
    var updateBy: String?
    var updateTime: String?
    
    var remark: String?
    var bannerTitle: String?
    
    // “0” “1”
    var bannerType: String?
    var bannerUrl: String?
    var bannerImg: String?
    var languageType: String?

    var params: [String: Any]?
}

class DMBannersModel: DMBaseModel {
    
    var data: [DMBannerModel]?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
    }
}

class DMRollingModel: DMBaseCommonModel {
    
    var itemName: String?
    var itemDesc: String?
    var itemContent: String?
    var path: String?
    var identifying: String?

    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
    }
}

class DMRollingReslutModel: DMBaseModel {
    
    var data: DMRollingModel?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
    }
}

/*
 {
     "equipmentId":null,
     "voiceId":1365,
     "name":"天气模式",
     "type":null,
     "loops":"1",
     "startTime":"00:00",
     "endTime":"23:59",
     "characteristic":"0",
     "seat":"北京市,北京市,昌平区",
     "weatherLimitIdentification":"0",
     "path":null
 }
 */
class DMDeviceSceneModel: DMBaseCommonModel {
    required init() {}
    
    var equipmentId: String?
    var voiceId: Int?
    // "天气模式",
    var name: String?
    var type: String?
    var loops: String?
    
    var startTime: String?
    var endTime: String?

    // // 模式标识（0:天气模式、1:限号模式、2：告警模式、3：快捷录音）
    var classification: String?
    var characteristic: String?
    // "天津市,天津市,河西区"
    var seat: String?
    var weatherLimitIdentification: String?

    var path: String?
}
class DMDeviceModel: DMBaseCommonModel {
    required init() {}
    // "remark": "学习模式",           // 当前使用模式名称
    
    var imsi: String?
    var name: String?
    var patternName: String?// 音量（80：低、90：中、100：高）
    var muteState: String?// 静音开关（0开 1关）
    var magneticState: String?// 门磁状态（0开 1关）
    
    var weatherState: String?// 天气状态（0开 1关）
    var limitNumberState: String?// 限号状态（0开 1关）
    var alarmState: String?// 告警状态（0开 1关）
    var synchronizationStatus: String?// 同步状态（0开 1关）
    var quickRecording: String?// 快捷录音状态（0开 1关）

    var userId: String?
    var battery: String?

    var wifiName: String?
    var bannerImg: String?
    var wifiPassword: String?

    var lng: String?
    var lat: String?
    
    var tsceneList: [DMDeviceSceneModel]?
    
    override func didFinishMapping() {
        super.didFinishMapping()
        if quickRecording == "0" {
            weatherState = "1"
            limitNumberState = "1"
            alarmState = "1"
        } else if alarmState == "0" {
            weatherState = "1"
            limitNumberState = "1"
        }
    }
    
    // 模式标识（0:天气模式、1:限号模式、2：告警模式、3：快捷录音）
    func getQuickRecordingScene() -> DMDeviceSceneModel? {
        guard let tsceneList = self.tsceneList else {
            return nil
        }
        if tsceneList.count == 0 { return nil }
        for item in tsceneList.reversed() {
            if item.classification == "3" {
                return item
            }
        }
        return nil
    }
}
class DMDeviceListModel: DMBaseModel {
    
    var data: [DMDeviceModel]?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
    }
}

class DMDeviceInfoModel: DMBaseModel {
    
    var data: DMDeviceModel?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
    }
}



class DMDeviceLogInfoModel: DMBaseModel {
    
    var data: [String]?
    
    /// 映射
    override func mapping(mapper: HelpingMapper) {
        super.mapping(mapper: mapper)
    }
}

class DMAreaChildModel: HandyJSON {
    required init() {}

    var id: Int?
    var label: String?
    var children: [DMAreaChildModel]?
    
    func didFinishMapping() {
        guard let child = children else {
            return
        }
        for item in child {
            if item.label == "市辖区" {
                item.label = label
            }
        }
    }
}


class DMAreaModel: DMBaseModel {
    var data: [DMAreaChildModel]?
}

class DMAddVoiceDataModel: DMBaseModel {
    var data: DMVoiceModel?
}
