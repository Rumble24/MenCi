//
//  HDToast.swift
//  Ideal
//
//  Created by darren on 2018/8/23.
//  Copyright © 2018年 陈亮陈亮. All rights reserved.
//

import UIKit

public enum IDToastPosition {
    case top
    case middle
    case bottom
}
public class IDToast: NSObject {
    // 默认纯文本、展示在window上、2秒消失、中间位置
    public static func id_show(msg: String, onView:UIView? = nil, duration:CGFloat? = nil, position: IDToastPosition? = .middle) {
        if UIApplication.shared.applicationState != .active {
            return
        }
        DispatchQueue.main.async {
            _ = IDToastUtils.init(msg: msg, onView: onView, duration: duration, position: position)
        }
    }
    
    // success=false展示错误的图片，success=true展示成功的图片
    public static func id_show(msg: String, imageType: IDToastUtilsImageType, onView:UIView? = nil, duration:CGFloat? = nil, position: IDToastPosition? = .middle) {
        DispatchQueue.main.async {
            _ = IDToastUtils.init(msg: msg, imageType: imageType, onView: onView, duration: duration, position: position)
        }
    }
    
    // commonView
    public static func id_show(view: UIView, onView:UIView? = nil, duration:CGFloat? = nil, position: IDToastPosition? = .middle) {
        DispatchQueue.main.async {
            _ = IDToastUtils.init(view: view, onView: onView, duration: duration, position: position)
        }
    }
}
