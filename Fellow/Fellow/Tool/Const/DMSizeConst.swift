//
//  DMSizeConst.swift
//  StartLive
//
//  Created by rumble on 2021/1/4.
//

import UIKit

/// 安全区域的大小
func iPhoneXSeries() -> UIEdgeInsets {
    if #available(iOS 13.0, *) {
        let scene = UIApplication.shared.connectedScenes.first
        guard let windowScene = scene as? UIWindowScene else { return .zero }
        guard let window = windowScene.windows.first else { return .zero }
        return window.safeAreaInsets
    } else if #available(iOS 11.0, *) {
        guard let window = UIApplication.shared.windows.first else { return .zero }
        return window.safeAreaInsets
    }
    return .zero
}

/// 判断是否为刘海屏幕
func getStatusBarHight() -> CGFloat {
    var statusBarHeight: CGFloat = 0
    if #available(iOS 13.0, *) {
        let scene = UIApplication.shared.connectedScenes.first
        guard let windowScene = scene as? UIWindowScene else { return 0 }
        guard let statusBarManager = windowScene.statusBarManager else { return 0 }
        statusBarHeight = statusBarManager.statusBarFrame.height
    } else {
        statusBarHeight = UIApplication.shared.statusBarFrame.height
    }
    return statusBarHeight
}

/// 刘海高度
let kAdaptNaviHeight = getStatusBarHight()
/// 导航栏高度
let kNaviHeight = getStatusBarHight() + 44
/// x 系列标签栏 底部横岗的高度
let kAdaptTabHeight = iPhoneXSeries().bottom
/// 标签栏高度
let kTabBarHeight = iPhoneXSeries().bottom + 49

// MARK: 屏幕尺寸相关
var kScreenWidth = UIScreen.main.bounds.width
var kScreenHeight = UIScreen.main.bounds.height

let kScreenBounds = UIScreen.main.bounds
let kLineWidth = 1 / UIScreen.main.scale

let kWRadio = (kScreenWidth / 375.0)
let kHRadio = (kScreenHeight / 667.0)

/// 弹窗圆角
let kPopViewRadius: CGFloat = 16

var kDialogWidth: CGFloat = (270 * kWRadio)

/// 首页
var mainBottomH = kScreenHeight - kNaviHeight - kTabBarHeight - 300 - 44

let mainTopH = (kScreenWidth - 32) * 300 / 750.0 + 16
