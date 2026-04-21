//
//  DMFunctionConst.swift
//  StarLive
//
//  Created by rumble on 2021/1/7.
//

import UIKit

func getJSONStringFromDictionary(dictionary:NSDictionary) -> String {
    if (!JSONSerialization.isValidJSONObject(dictionary)) {
        print("无法解析出JSONString")
        return ""
    }
    let data : NSData! = try? JSONSerialization.data(withJSONObject: dictionary, options: []) as NSData?
    let JSONString = NSString(data:data as Data,encoding: String.Encoding.utf8.rawValue)
    return JSONString! as String
}

func getJSONStringFromArray(array:[String]) -> String {
    if (!JSONSerialization.isValidJSONObject(array)) {
        print("无法解析出JSONString")
        return ""
    }
    let data : NSData! = try? JSONSerialization.data(withJSONObject: array, options: []) as NSData?
    let JSONString = NSString(data:data as Data,encoding: String.Encoding.utf8.rawValue)
    return JSONString! as String
}

/// 返回字符串是否为空 String() 和 "" 全部返回true  "   " 返回false
func isBlank(str: String?) -> Bool {
    if str != nil && !str!.isEmpty {
        return false
    }
    return true
}

func getSafeString(_ str: String?) -> String {
    if isBlank(str: str) {
        return ""
    }
    return str!
}

func getWeekDay(row: Int?) -> String {
    if row == 1 { return "week1".localized }
    if row == 2 { return "week2".localized }
    if row == 3 { return "week3".localized }
    if row == 4 { return "week4".localized }
    if row == 5 { return "week5".localized }
    if row == 6 { return "week6".localized }
    return "week7".localized
}

///  印尼:id    阿拉伯:ar    Hindi: hi  英语：en  汉语：zh
///  阿拉伯:     ars
///  繁体中文   zh      zh-Hant-HK/zh-Hant-CN
///  英文 en  en-CN
///  UK en  en-GB
///  日语   ja
///  法语 fr  fr-CA"
///
func getLanguageCode() -> String {
    guard let localeLanguageCode = getPreferredLocale().languageCode else { return "en" }
    var code = localeLanguageCode
    if localeLanguageCode.hasPrefix("ars") {
        code = "ar"
    }
    if getPreferredLocale().identifier.hasPrefix("zh-Hant") {
        code = "cht"
    }
    debugPrint("getLanguageCode code \(code)")
    return code
}

func getPreferredLocale() -> Locale {
    guard let preferredIdentifier = Locale.preferredLanguages.first else {
        return Locale.current
    }
    debugPrint("getLanguageCode  \(preferredIdentifier)  \(Locale(identifier: preferredIdentifier).languageCode ?? "")")
    return Locale(identifier: preferredIdentifier)
}


func isZhLang() -> Bool {
    return getLanguageCode().contains("zh")
}

///  印尼:id    阿拉伯:ar    Hindi: hi  英语：en  汉语：zh
func isArabian() -> Bool {
    if getLanguageCode() == "ar" {
        return true
    }
    return false
}

/// 生成128位值的唯一随机数。
func getUUIDString() -> String {
    let uuidRef = CFUUIDCreate(nil)
    let uuidStringRef = CFUUIDCreateString(nil, uuidRef)
    return uuidStringRef as String? ?? ""
}

func getCurrentControllerView() -> UIView {
    if let view = UIViewController.getCurrentViewController()?.view {
        return view
    }
    return keyWindow()
}


// MARK: - 当前window
func keyWindow() -> UIWindow {
     if #available(iOS 15.0, *) {
         let keyWindow = UIApplication.shared.connectedScenes
             .map({ $0 as? UIWindowScene })
             .compactMap({ $0 })
             .first?.windows.first ?? UIWindow()
         return keyWindow
     }else {
         let keyWindow = UIApplication.shared.windows.first ?? UIWindow()
         return keyWindow
     }
 }


func getRootControllerView() -> UIView {
    if let view = UIViewController.getRootViewController()?.view {
        return view
    }
    return UIApplication.shared.keyWindow!
}

func gotoRootViewController(_ animated: Bool) {
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
//    if let tabbar = appDelegate.window?.rootViewController as? TabBarController {
//        guard let naVC = tabbar.selectedViewController as? NavigationController else { return }
//        naVC.dismiss(animated: animated, completion: nil)
//        naVC.popToRootViewController(animated: animated)
//    }
}

func systemNoCancelAlert(_ title: String?, _ message: String?, _ doneTitle: String? = "comm_yes".localized, doneBlock: (() -> ())? = nil) {
    if isBlank(str: title) && isBlank(str: message) {
        return
    }
    let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: doneTitle, style: .default, handler: { (UIAlertAction) in
        doneBlock?()
    }))
    UIViewController.getCurrentViewController()?.present(alert, animated: true, completion: nil)
}

func systemAlert(_ title: String?,
                 _ message: String? = "",
                 _ doneTitle: String? = "comm_yes".localized,
                 doneBlock: (() -> ())? = nil,
                 cancelBlock: (() -> ())? = nil) {
    if isBlank(str: title) && isBlank(str: message) {
        return
    }
    let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: doneTitle, style: .default, handler: { (UIAlertAction) in
        doneBlock?()
    }))
    alert.addAction(UIAlertAction(title: "comm_no".localized, style: .cancel, handler: { (UIAlertAction) in
        cancelBlock?()
    }))
    UIViewController.getCurrentViewController()?.present(alert, animated: true, completion: nil)
}

func isShowFamilyRedViewOnlyOnce() -> Bool {
    let key = "isShowFamilyRedViewOnlyOnce"
    if let data = UserDefaults.standard.value(forKey: key) as? Bool {
        return data
    } else {
        return false
    }
}



let defaultAvatar = UIImage(named: "default_avatar")
let defaultHolderImage = UIImage(named: "default_placeholder")
let defaultStarHolderImage = UIImage(named: "default_star_live")


