//
//  MyLanguageManager.swift
//  smart_light
//
//  Created by jingwei on 2023/12/26.
//

import UIKit

import Foundation

class DMLangManager: NSObject {

    fileprivate static let kChooseLanguageKey = "ChooseLanguage"
    /// 单例
    static let shared = DMLangManager()

    var language: Language
    private override init() {
        // 第一次初始语言, 看手机是什么语言
        language = DMLangManager.localeIsChinese() ? .Chinese : .English
        super.init()
    }
    // zh
    enum Language: String {
        /// 请注意, 这个命名不是随意的, 是根据你本地的语言包,可以show in finder 看到. en.lproj / zh-Hans.lproj
        case Chinese = "zh-Hans"
        case ChineseTW = "zh-Hant"
        case ChineseHK = "zh-HK"
        case English = "en"
        case E = "ru"
        case ALaBo = "ar"
        case Han = "ko"
        case Ri = "ja"
        case Fa = "fr"
        case De = "de"
        case YinNi = "id"
        case XiBanYa = "es"
        case HeLan = "nl"
        case TuErQi = "tr"
        case PuTaoYa = "pt-PT"
        case TaiYu = "th"
        case MaLaiYu = "ms"
        case YiDaLi = "it"
        var code: String {
            return rawValue
        }
    }
    /// 判断手机语言是不是中文
    static func localeIsChinese() -> Bool {
        if let lang = Locale.preferredLanguages.first {
            return lang.hasPrefix("zh") ? true : false ;
        } else {
            return false
        }

    }


    /// 保存所选的语言
    static func saveLanguage(chooseLanguage:Language) {
        UserDefaults.standard.set(chooseLanguage.rawValue, forKey: DMLangManager.kChooseLanguageKey)
    }
    
    /// 获取上次保存的语言,如果从未保存过，获取回来的是Chinese
    /// 空的话 使用系统默认的
    static func currentLanguage() -> Language? {
       let langString = UserDefaults.standard.string(forKey: kChooseLanguageKey)
        guard let desLangString = langString else {
            return nil
        }
      return Language(rawValue: desLangString)
    }

}
private var bundleByLanguageCode: [String: Foundation.Bundle] = [:]
extension DMLangManager.Language {
    var bundle: Foundation.Bundle? {
        /// 存起来, 避免一直创建
        if let bundle = bundleByLanguageCode[code] {
            return bundle
        } else {
            let mainBundle = Foundation.Bundle.main
            if let path = mainBundle.path(forResource: code, ofType: "lproj"),
                let bundle = Foundation.Bundle(path: path) {
                bundleByLanguageCode[code] = bundle
                return bundle
            } else {
                return nil
            }
        }
    }
}
/// 首先, 我们会在启动时设置成我们自己的Bundle,这样就可以做到,当使用时会调用这个方法.
class MyBundle: Foundation.Bundle {
    override func localizedString(forKey key: String, value: String?, table tableName: String?) -> String {
        if let bundle = DMLangManager.shared.language.bundle {
            return bundle.localizedString(forKey: key, value: value, table: tableName)
        } else {
            return super.localizedString(forKey: key, value: value, table: tableName)
        }
    }
}

