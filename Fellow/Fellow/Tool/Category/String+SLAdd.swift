//
//  String+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/1/13.
//

import UIKit

extension String {
    
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }

    /// 返回宽度
    func widthForNoamalFont(font: CGFloat) -> CGFloat {
        return ceil(self.getNormalStrSize(font: UIFont.systemFont(ofSize: font), w: CGFloat.greatestFiniteMagnitude, h: CGFloat.greatestFiniteMagnitude).width)
    }
    
    /// 返回5的倍数
    func widthForFiveMultiple(font: UIFont) -> CGFloat {
        let flo = ceil(self.getNormalStrSize(font: font, w: CGFloat.greatestFiniteMagnitude, h: CGFloat.greatestFiniteMagnitude).width)
        if flo.truncatingRemainder(dividingBy: 5) > 0 {
            let integer = Int32(flo) / 5 + 1
            return CGFloat(integer * 5)
        }
        return flo
    }
    
    /// 返回宽度
    func width(font: UIFont) -> CGFloat {
        return ceil(self.getNormalStrSize(font: font, w: CGFloat.greatestFiniteMagnitude, h: CGFloat.greatestFiniteMagnitude).width)
    }
    /// 返回高度
    func height(font: UIFont, width:CGFloat) -> CGFloat {
        return ceil(self.getNormalStrSize(font: font, w: width, h: CGFloat.greatestFiniteMagnitude).height)
    }
    
    /// 返回字符串的size
    func getNormalStrSize(font: UIFont, w: CGFloat, h: CGFloat) -> CGSize {
        var attr = NSMutableDictionary() as! [NSAttributedString.Key : Any]
        attr[NSAttributedString.Key.font] = font
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineBreakMode = .byWordWrapping
        attr[NSAttributedString.Key.paragraphStyle] = paragraphStyle
        
        let strSize = self.boundingRect(with: CGSize(width: w, height: h), options: .usesLineFragmentOrigin, attributes: attr , context: nil).size
        return strSize
    }
    
    /// 字符串转字典
    func toDictionary() -> [String : Any] {
        var result = [String : Any]()
        guard !self.isEmpty else { return result }
        guard let dataSelf = self.data(using: .utf8) else {
            return result
        }
        if let dic = try? JSONSerialization.jsonObject(with: dataSelf,
                           options: .mutableContainers) as? [String : Any] {
            result = dic
        }
        return result
    }
    
    func parametersFromQuery() -> [String: Any]? {
        var result = [String : Any]()
        let sanitizedUrl1 = self.replacingOccurrences(of: "#", with: "")
        let sanitizedUrl = sanitizedUrl1.replacingOccurrences(of: "/", with: "")
        if let url: URL = URL(string: sanitizedUrl) {
            result = url.parametersFromQueryString ?? result
        }
        return result
    }
    
    func fixUrlString() -> String {
        if self.hasSuffix("#") {
            let string = self.subString(to: self.count - 1)
            return string
        }
        if self.hasSuffix("#/") {
            let string = self.subString(to: self.count - 2)
            return string
        }
        return self
    }
    
    /// 截取字符串
    /// - Parameters:
    ///   - begin: 开始截取的索引
    ///   - count: 需要截取的个数
    /// - Returns: 字符串
    func substring(start: Int, _ count: Int) -> String {
        let begin = index(startIndex, offsetBy: max(0, start))
        let end = index(startIndex, offsetBy: min(count, start + count))
        return String(self[begin..<end])
    }
    
    /// 字符串截取函数
    func subString(to index: Int) -> String {
        if index >= self.count {
            return String(self[..<self.index(self.startIndex, offsetBy: self.count)])
        }
        return String(self[..<self.index(self.startIndex, offsetBy: index)])
    }
    
    /// 字符串截取函数
    func subString(from index: Int) -> String {
        if index >= self.count {
            return String(self[self.index(self.startIndex, offsetBy: self.count)...])
        }
        return String(self[self.index(self.startIndex, offsetBy: index)...])
    }
    
    func subString(from index: Int, offSet: Int) -> String {
        let begin = self.subString(from: index)
        let str = begin.subString(to: offSet)
        return str
    }
    
    /// range转换为NSRange
    func nsRange(from range: Range<String.Index>) -> NSRange {
        return NSRange(range, in: self)
    }
    
    //时间戳转成字符串
    static func timeIntervalChangeToTimeStr(timeInterval:Double, _ dateFormat:String? = "yyyy-MM-dd HH:mm:ss") -> String {
        let date = Date.init(timeIntervalSince1970: timeInterval)
        let formatter = DateFormatter.init()
        if dateFormat == nil {
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        }else{
            formatter.dateFormat = dateFormat
        }
        return formatter.string(from: date)
    }
    
    //时间戳转成字符串 获取的是系统的时间
    static func getNowTimeStr( _ dateFormat:String? = "yyyy-MM-dd HH:mm:ss") -> String {
        let formatter = DateFormatter.init()
        if dateFormat == nil {
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        }else{
            formatter.dateFormat = dateFormat
        }
        return formatter.string(from: Date())
    }
    
    func isChinese() -> Bool {
        for (_, value) in self.enumerated() {
            if ("\u{4E00}" <= value  && value <= "\u{9FA5}") {
                return true
            }
        }
        return false
    }
    
    var containsEmoji: Bool {
        for scalar in unicodeScalars {
            switch scalar.value {
            case 0x1F600...0x1F64F, // Emoticons
                 0x1F300...0x1F5FF, // Misc Symbols and Pictographs
                 0x1F680...0x1F6FF, // Transport and Map
                 0x2600...0x26FF,   // Misc symbols
                 0x2700...0x27BF,   // Dingbats
                 0xFE00...0xFE0F,   // Variation Selectors
                 0x1F900...0x1F9FF, // Supplemental Symbols and Pictographs
                 0x1F1E6...0x1F1FF: // Flags
                return true
            default:
                continue
            }
        }
        return false
    }
    
    /*
     *去掉所有空格
     */
    var removeAllSapce: String {
        return self.replacingOccurrences(of: " ", with: "", options: .literal, range: nil)
    }
}

extension String {
 
    func validateEmail() -> Bool {
        let emailRegex: String = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,4}"
        return self.regularMatch(emailRegex)
    }
    
    /// 手机号格式校验
    var isPhoneNum: Bool {
        ///如果是直接复制的通信录，可能中间有空格，需要去除
        let telStr = self.components(separatedBy: CharacterSet.whitespaces).joined(separator: "")
        /// 手机号格式弱校验 只要求1开头3-9
        //let phoneRegex: String = "^(1[3-9])\\d{9}$"
        /// 也可强校验
        let phoneRegex =  "^[1][3,4,5,7,8][0-9]{9}$"

        return telStr.regularMatch(phoneRegex)
    }

    /// 正则匹配用户身份证号15或18位
    var isIdCard: Bool {
        return regularMatch("(^[0-9]{15}$)|([0-9]{17}([0-9]|X|x)$)")
        
    }
    
    /// 判断是否都是数字
    var isOnlyNumber: Bool {
        return regularMatch("^[0-9]*$")
    }
    
    /// 是否整数，或者最多有两位小数
    var isDecimals: Bool{
        return regularMatch("^[0-9]+(\\.[0-9]{1,2})?$")
    }
    
    private func regularMatch(_ pred: String ) -> Bool {
        let regex = NSPredicate(format: "SELF MATCHES %@", pred)
        let isMatch: Bool = regex.evaluate(with: self)
        return isMatch
    }
}

extension URL {
    public var parametersFromQueryString : [String: Any]? {
        guard let components = URLComponents(url: self, resolvingAgainstBaseURL: false),
        let queryItems = components.queryItems else {
            return [String : Any]()
        }
        return queryItems.reduce(into: [String: Any]()) { (result, item) in
            result[item.name] = item.value
        }
    }
}
