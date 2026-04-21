//
//  UIImage+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/1/12.
//

import UIKit
import SwiftUI


extension UIImage {
    
    //locations 颜色所在位置（范围0~1)
    static func dm_createImage(size:CGSize, colors:Array<CGColor> = [], locations:[CGFloat] = [],direction:SLGradientType) -> UIImage {
        
        UIGraphicsBeginImageContextWithOptions(size, true, 1)
        
        //获取绘图上下文
        guard let context = UIGraphicsGetCurrentContext() else {
            return UIImage()
        }
         
        //使用rgb颜色空间
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        //生成渐变色（count参数表示渐变个数）
        let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: locations)
         
        var start = CGPoint();
        var end = CGPoint();
        
        switch direction {
        case .leftToRight:
            start = CGPoint(x: 0, y: 0)
            end = CGPoint(x: size.width, y: 0)
            break
        case .rightToLeft:
            start = CGPoint(x: size.width, y: 0)
            end = CGPoint(x: 0, y: 0)
            break
        case .topToBottom:
            start = CGPoint(x: 0, y: 0)
            end = CGPoint(x: 0, y: size.height)
            break
        case .leftBottomToRightTop:
            start = CGPoint(x: 0, y: size.height)
            end = CGPoint(x: size.width, y: 0)
            break
        case .topToRightBottom:
            start = CGPoint(x: 0, y: 0)
            end = CGPoint(x: size.width, y: size.height)
            break
        }

        //绘制渐变
        if gradient != nil {
            context.drawLinearGradient(gradient!, start: start, end: end, options: .drawsAfterEndLocation)
        } else {
            return UIImage()
        }
        guard let image = UIGraphicsGetImageFromCurrentImageContext() else {
            return UIImage()
        };
        ///context.restoreGState()
        UIGraphicsEndImageContext()
        return image;
    }
    
    func base64String() -> String {
        let imgData = self.jpegData(compressionQuality: 1.0)
        return imgData?.imageDataBase64String() ?? ""
    }
    
    func ht_avatarImage(size: CGSize?, backColor: UIColor = UIColor(white: 1, alpha: 0.01), lineColor: UIColor = UIColor.lightGray) -> UIImage? {
        
        var size = size
        if size == nil {
            size = self.size
        }
        let rect = CGRect(origin: CGPoint(), size: size!)
        
        UIGraphicsBeginImageContextWithOptions(rect.size, true, 0)
        
        backColor.setFill()
        UIRectFill(rect)
        
        let path = UIBezierPath(ovalIn: rect)
        path.addClip()
        
        draw(in: rect)
        
        let ovalPath = UIBezierPath(ovalIn: rect)
        ovalPath.lineWidth = 2
        lineColor.setStroke()
        ovalPath.stroke()
        
        let result = UIGraphicsGetImageFromCurrentImageContext()
        
        UIGraphicsEndImageContext()
        
        return result
    }
    
    /// 压缩图片到 maxLength字节以内
    func changeImageSize(target: CGSize) -> UIImage? {
        let sourceImage = self
        var resultImage: UIImage?

        UIGraphicsBeginImageContext(target)
        
        var thRect = CGRect.zero
        thRect.origin = .zero
        thRect.size = target
        sourceImage.draw(in: thRect)
        resultImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        
        return resultImage
    }
    
    
    static func dm_image(color: UIColor, size:CGSize) -> UIImage? {
        if (size.width <= 0 || size.height <= 0) {
            return nil
        }
            
        let rect = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        UIGraphicsBeginImageContextWithOptions(size, true, 1)
        //获取绘图上下文
        guard let context = UIGraphicsGetCurrentContext() else {
            return nil
        }
        
        context.setFillColor(color.cgColor);
        context.fill(rect);
        let image = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        return image;
    }
    
    open class func flipped(name: String) -> UIImage? {
        if isArabian() {
            return UIImage(named: name)?.imageFlippedForRightToLeftLayoutDirection()
        } else {
            return UIImage(named: name)
        }
    }
}
