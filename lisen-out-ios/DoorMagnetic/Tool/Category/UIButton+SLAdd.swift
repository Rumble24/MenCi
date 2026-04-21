//
//  UIButton+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/1/7.
//

import UIKit
import Kingfisher

extension UIButton {
    convenience init(imageStr: String = "", bgColor: UIColor = .clear, cornerRadius: CGFloat = 0, target: Any? = nil, action: Selector? = nil) {
        self.init(type: .custom)
        if !isBlank(str: imageStr) {
            self.setImage(UIImage(named: imageStr), for: .normal)
        }
        self.backgroundColor = bgColor
        if cornerRadius != 0 {
            self.layer.cornerRadius = cornerRadius
            self.layer.masksToBounds = true
        }
        
        if target != nil && action != nil {
            addTarget(target, action: action!, for: .touchUpInside)
        }
    }
    
    convenience init(title: String, titleColor: UIColor, font:UIFont, target: Any? = nil, action: Selector? = nil) {
        self.init(type: .custom)
        self.setTitle(title, for: .normal)
        self.setTitleColor(titleColor, for: .normal)
        self.titleLabel?.font = font
        
        if target != nil && action != nil {
            addTarget(target, action: action!, for: .touchUpInside)
        }
    }
    
    convenience init(imageStr: String? = nil, title: String? = nil, titleColor: UIColor? = nil, font:UIFont? = nil, bgColor: UIColor? = nil, cornerRadius: CGFloat = 0, borderColor: UIColor? = nil, borderWidth: CGFloat = 0, target: Any? = nil, action: Selector? = nil) {
        self.init(type: .custom)
        if !isBlank(str: imageStr) {
            self.setImage(UIImage(named: imageStr!), for: .normal)
        }
        if !isBlank(str: title) {
            self.setTitle(title, for: .normal)
        }
        if font != nil {
            self.titleLabel?.font = font
        }
        if titleColor != nil {
            self.setTitleColor(titleColor, for: .normal)
        }
        if bgColor != nil {
            self.backgroundColor = bgColor
        }
        if cornerRadius != 0 {
            self.layer.cornerRadius = cornerRadius
            self.layer.masksToBounds = true
        }
        if borderColor != nil {
            self.layer.borderColor = borderColor?.cgColor
        }        
        if borderWidth != 0 {
            self.layer.borderWidth = borderWidth
        }
        
        if target != nil && action != nil {
            addTarget(target, action: action!, for: .touchUpInside)
        }
    }
    
    
    func setImageWithUrlStr(url:String?, placeholder:UIImage? = nil) {
        contentMode = .scaleAspectFill
        if let mUrl = UIImageView.getImageUrl(url: url) {
            self.kf.setImage(with: mUrl, for: .normal, placeholder: placeholder, progressBlock: nil)
        } else {
            self.setImage(placeholder, for: .normal)
        }
    }
}
