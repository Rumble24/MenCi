//
//  SLFont+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/9/14.
//

import UIKit

extension UIFont {
    
    open class func mediumFont(ofSize fontSize: CGFloat) -> UIFont {
        return .systemFont(ofSize: fontSize, weight: .medium)
    }
    
    open class func italicBoldFont(ofSize fontSize: CGFloat) -> UIFont {
        if let font = UIFont.init(name: "Arial-BoldItalicMT", size: fontSize) {
            return font
        } else {
            return UIFont.systemFont(ofSize: fontSize)
        }
    }
}
