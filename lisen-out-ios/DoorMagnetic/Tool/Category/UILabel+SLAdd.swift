//
//  UILabel+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/1/7.
//

import UIKit

extension UILabel {
    convenience init(text:String = "", font: UIFont, textColor: UIColor, textAlignment: NSTextAlignment = .left, bgColor: UIColor? = nil, cornerRadius: CGFloat = 0) {
        self.init()
        self.text = text
        self.font = font
        self.textColor = textColor
        if textAlignment == .left && isArabian() {
            self.textAlignment = .right
        } else if textAlignment == .right && isArabian() {
            self.textAlignment = .left
        } else {
            self.textAlignment = textAlignment
        }
        if bgColor != nil {
            self.backgroundColor = bgColor
        }
        if cornerRadius != 0 {
            self.layer.cornerRadius = cornerRadius
            self.layer.masksToBounds = true
        }
    }
}
