//
//  UIImageView+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/1/21.
//

import UIKit
import Kingfisher

extension UIImageView {
    
    convenience init(cornerRadius: CGFloat = 0, borderColor: UIColor? = nil, borderWidth: CGFloat = 0, target: Any? = nil, action: Selector? = nil) {
        self.init()
        self.layer.masksToBounds = true
        if cornerRadius != 0 {
            self.layer.cornerRadius = cornerRadius
        }
        contentMode = .scaleAspectFit
        if borderColor != nil {
            self.layer.borderColor = borderColor?.cgColor
        }
        
        if borderWidth != 0 {
            self.layer.borderWidth = borderWidth
        }
        
        if target != nil && action != nil {
            isUserInteractionEnabled = true
            addGestureRecognizer(UITapGestureRecognizer.init(target: target, action: action))
        }
    }

    convenience init(loacalImageStr: String, bgColor: UIColor = .clear, cornerRadius: CGFloat = 0, borderColor: UIColor? = nil, borderWidth: CGFloat = 0, target: Any? = nil, action: Selector? = nil) {
        self.init()
        contentMode = .scaleAspectFit
        self.layer.masksToBounds = true
        self.image = UIImage(named: loacalImageStr)
        self.backgroundColor = bgColor
        if cornerRadius != 0 {
            self.layer.cornerRadius = cornerRadius
        }
        if borderColor != nil {
            self.layer.borderColor = borderColor?.cgColor
        }
        
        if borderWidth != 0 {
            self.layer.borderWidth = borderWidth
        }
        
        if target != nil && action != nil {
            isUserInteractionEnabled = true
            addGestureRecognizer(UITapGestureRecognizer.init(target: target, action: action))
        }
    }
    
    convenience init(loacalImage: UIImage?, bgColor: UIColor = .clear, cornerRadius: CGFloat = 0, borderColor: UIColor? = nil, borderWidth: CGFloat = 0, target: Any? = nil, action: Selector? = nil) {
        self.init()
        self.image = loacalImage
        self.backgroundColor = bgColor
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
            isUserInteractionEnabled = true
            addGestureRecognizer(UITapGestureRecognizer.init(target: target, action: action))
        }
    }
    
    func setImageWithUrlStr(url:String?, placeholder:UIImage? = nil) {
        contentMode = .scaleAspectFill
        if isBlank(str: url) {
            self.image = placeholder
            return
        }
        if let mUrl = UIImageView.getImageUrl(url: DMDomin + url!) {
            self.kf.setImage(with: mUrl, placeholder: placeholder)
        } else {
            self.image = placeholder
        }
    }
    
//    static func getKFOptions() -> KingfisherOptionsInfo {
//        return [.processor(WebPProcessor.default), .cacheSerializer(WebPSerializer.default)]
//    }

    static func getImageUrl(url:String?) -> URL? {
        if isBlank(str: url) {
            return nil
        }

        /// 下面这个也被转码 % 被转码
        let charSet = NSMutableCharacterSet()
        charSet.formUnion(with: CharacterSet.urlQueryAllowed)
        charSet.addCharacters(in: "#")
        charSet.addCharacters(in: "%")
        if let mUrl = URL(string: url?.addingPercentEncoding(withAllowedCharacters: charSet as CharacterSet) ?? "") {
            return mUrl
        } else {
            return nil
        }
    }
}
