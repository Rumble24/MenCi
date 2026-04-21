//
//  CALayer+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/1/12.
//

import UIKit

extension CALayer {
    ///  类方法 切圆角 需要传入大小
    static func dm_clipCornerLayer(corner: UIRectCorner, cornerRadius: CGFloat,frame: CGRect) -> CAShapeLayer {
        let path = UIBezierPath(roundedRect: frame, byRoundingCorners: corner, cornerRadii: CGSize(width: cornerRadius, height: cornerRadius))
        let maskLayer = CAShapeLayer()
        maskLayer.frame = frame
        maskLayer.path = path.cgPath
        return maskLayer;
    }
    
    /// 类方法 渐变色
    static func dm_gradientLayer(colors:[CGColor], direction: SLGradientType) -> CAGradientLayer {
        
        var start = CGPoint();
        var end = CGPoint();
        
        switch direction {
        case .leftToRight:
            start = CGPoint(x: 0, y: 0)
            end = CGPoint(x: 1, y: 0)
            break
        case .rightToLeft:
            start = CGPoint(x: 1, y: 0)
            end = CGPoint(x: 0, y: 0)
            break
        case .topToBottom:
            start = CGPoint(x: 0, y: 0)
            end = CGPoint(x: 0, y: 1)
            break
        case .leftBottomToRightTop:
            start = CGPoint(x: 0, y: 1)
            end = CGPoint(x: 1, y: 0)
            break
        case .topToRightBottom:
            start = CGPoint(x: 0, y: 0)
            end = CGPoint(x: 1, y: 1)
            break
        }

        let gradientLayer: CAGradientLayer = CAGradientLayer()
        gradientLayer.type = .axial;
        gradientLayer.colors = colors
        gradientLayer.startPoint = start
        gradientLayer.endPoint = end
        return gradientLayer
    }
}




