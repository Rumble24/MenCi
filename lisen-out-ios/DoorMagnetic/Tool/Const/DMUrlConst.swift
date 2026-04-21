//
//  DMUrlConst.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/1.
//
// languageType：cn                           // 必填，语言分类(中文：cn,英语：en,马来语：ms,俄语：ru,阿拉伯语：ar,韩语：ko,日语：ja,法语：fr,德语：de,波兰语：pl,西班牙语：es,荷兰语：nl,土耳其语：tr,葡萄牙语：pt,泰语：th,意大利语：it)

import Foundation

let DMDomin = "https://mc.tjcniot.com/apis/"

// 获取手机验证码
let postCode = "sms/code"
// 1.2 注册
let postRegister = "register"
// 1.3 账号登录-获取验证码
let getCodeImage = "captchaImage"
// 1.4 账号登录
let postLogin = "login"
// 1.5 手机号验证码登录
let postCodeLogin = "sms/login"
// 1.6 获取用户信息
let getInfo = "getInfo"
// 1.8 退出登录
let postLogout = "logout"
// 1.9 三方邮箱登录
let postSocialLogin = "socialLogin"

// 1.10 手机号/邮箱忘记密码
let postForgotPwd = "forgotPwd"
// 1.7 手机号/邮箱修改密码
let postSmsUpdatePwd = "smsUpdatePwd"

let getUserLogout = "userLogout"

//   2.1  查询设备列表
let getDeviceList = "equipment/getList"
//   2.2 绑定设备
let postAddDevice = "equipment/add"
//   2.3 获取设备详细信息{id}
let getDeviceInfo = "equipment/getInfo/"
//   2.4 修改设备
let postEditDevice = "equipment/edit"
//   2.5 解绑设备{id}
let getDeleteDevice = "equipment/delete/"
//   2.7 还原设备{id}
let getReductionDevice = "equipment/reduction/"
//   2.8 非绑定用户删除设备{id}
let getRemoveDevice = "equipment/remove/"
//   2.9 设备开门记录列表{imsi}
let getAlarmLogInfo = "equipment/getAlarmLogInfo/"


//   3.1 查询模式列表的设备名称和id
let getSceneList = "scene/getList"
//   3.2 根据设备id、语言分类查询模式列表 /scene/getTSceneList/{equipmentid}/{languageType}
let getTSceneList = "scene/getTSceneList/"
//   3.3 新增模式
let postAddScene = "scene/add"
//   3.4 获取模式详细信息{id}
let getSceneInfo = "scene/getInfo/"
//   3.5 修改模式
let postEditScene = "scene/edit"
//   3.6 删除模式{id}
let getDeleteScene = "scene/delete/"



//   4.1 查询语音分类名称及图标{languageType}
let getTVoiceTypeIconList = "voice/getTVoiceTypeIconList"
//   4.2 根据语音分类id（我的作品传参内容为userid）查询语音列表 {id}
let getVoiceList = "voice/getList/"
//   4.3 推荐、热门语音
let getRecommendHotList = "voice/getRecommendHotList/"
//   4.4 新增语音
let postAddVoice = "voice/add"
//   4.5 语音上传
let postVoiceUpload = "voice/uploadFile"
//   4.6 删除语音{id}
let getDeleteVoice = "voice/delete/"
//   4.7 获取语音详情（快捷录音的历史录音）
let getVoiceInfo = "voice/getInfo/"



//   5.1 轮播图接口{languageType}
let getBaneer = "loadBaneer"
//   5.2 公告管理接口  /loadItems/{languageType}/{identifying}
// 首页喇叭内容
let getRollingNotifications = "sms/loadItems/rollingNotifications"
// 用户协议
let getUserAgreement = "sms/loadItems/userAgreement"
// 隐私政策
let getPrivacyPolicy = "sms/loadItems/privacyPolicy"
// 用户使用手册
let getUserManual = "sms/loadItems/userManual"

// 5.3 用户反馈接口
let postFeedback = "feedback/add"
// 5.4 公用文件上传
let postUploadFile = "common/uploadFile"
// 5.5 中文区域地址接口
let getArea = "area/treeselect"


// 5.6 获取设备固件版本信息
let getFirmwareInfo = "firmware/getInfo"
