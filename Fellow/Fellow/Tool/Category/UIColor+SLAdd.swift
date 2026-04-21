//
//  UIColor+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/1/12.
//

import UIKit

enum SLGradientType {
    case leftToRight
    case rightToLeft
    case topToBottom
    case leftBottomToRightTop
    case topToRightBottom
}

extension UIColor {
    // AHEX String -> UIColor
    convenience init(ahexString: String) {
        let hexString = ahexString.trimmingCharacters(in: .whitespacesAndNewlines)
        let scanner = Scanner(string: hexString)
         
        if hexString.hasPrefix("#") {
            scanner.scanLocation = 1
        }
         
        var color: UInt32 = 0
        scanner.scanHexInt32(&color)
         
        let mask = 0x000000FF
        let a = Int(color >> 24) & mask
        let r = Int(color >> 16) & mask
        let g = Int(color >> 8) & mask
        let b = Int(color) & mask

        let alpha  = CGFloat(a) / 255.0
        let red   = CGFloat(r) / 255.0
        let green = CGFloat(g) / 255.0
        let blue  = CGFloat(b) / 255.0
        
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
    
    // Hex String -> UIColor
    convenience init(hexString: String, alpha: CGFloat = 1) {
        let hexString = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        let scanner = Scanner(string: hexString)
         
        if hexString.hasPrefix("#") {
            scanner.scanLocation = 1
        }
         
        var color: UInt32 = 0
        scanner.scanHexInt32(&color)
         
        let mask = 0x000000FF
        let r = Int(color >> 16) & mask
        let g = Int(color >> 8) & mask
        let b = Int(color) & mask
         
        let red   = CGFloat(r) / 255.0
        let green = CGFloat(g) / 255.0
        let blue  = CGFloat(b) / 255.0
         
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
     
    // UIColor -> Hex String
    var hexString: String? {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
         
        let multiplier = CGFloat(255.999999)
         
        guard self.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return nil
        }
         
        if alpha == 1.0 {
            return String(
                format: "#%02lX%02lX%02lX",
                Int(red * multiplier),
                Int(green * multiplier),
                Int(blue * multiplier)
            )
        }
        else {
            return String(
                format: "#%02lX%02lX%02lX%02lX",
                Int(red * multiplier),
                Int(green * multiplier),
                Int(blue * multiplier),
                Int(alpha * multiplier)
            )
        }
    }
    
    /// RGB 颜色
    static func RGB(_ r: Float, _ g: Float, _ b: Float, _ alpha: Float = 1) -> UIColor {
        return UIColor(red: CGFloat(r/Float(255)), green: CGFloat(g/Float(255)), blue: CGFloat(b/Float(255)), alpha: CGFloat(alpha))
    }
    /// 随机色
    static func SLRandomColor() -> UIColor {
        let r = Float(arc4random() % 256)
        let g = Float(arc4random() % 256)
        let b = Float(arc4random() % 256)
        return RGB(r, g, b)
    }
    
    /// rgb数组
    func convertRGB() -> [Int]? {
        var fRed : CGFloat = 0
        var fGreen : CGFloat = 0
        var fBlue : CGFloat = 0
        var fAlpha: CGFloat = 0
        if self.getRed(&fRed, green: &fGreen, blue: &fBlue, alpha: &fAlpha) {
            let iRed = Int(fRed * 255.0)
            let iGreen = Int(fGreen * 255.0)
            let iBlue = Int(fBlue * 255.0)
            return [iRed, iGreen, iBlue]
        } else {
            return [13, 122, 255]
        }
    }
    
    static func dm_blendedColor(size:CGSize, colors:Array<CGColor> = [], locations:[CGFloat] = [],direction:SLGradientType) -> UIColor {
        
        var aDirection = direction
        if isArabian() {
            if aDirection == .leftToRight {
                aDirection = .rightToLeft
            }
            else if aDirection == .rightToLeft {
                aDirection = .leftToRight
            }
        }
        
        let image = UIImage.dm_createImage(size: size, colors: colors, locations: locations, direction: aDirection)
        return UIColor.init(patternImage: image)
    }
    
    /// 透明渐变 存在问题
    static func dm_blendedColor(colors1 : UIColor, colors2 : UIColor, size:CGSize, direction: SLGradientType = .topToBottom) -> UIColor {
        let image = UIImage.dm_createImage(size: size, colors: [colors1.cgColor,colors2.cgColor], locations: [0,1], direction: direction)
        return UIColor.init(patternImage: image)
    }
    
}
