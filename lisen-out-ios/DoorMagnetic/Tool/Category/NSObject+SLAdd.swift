//
//  NSObject+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/1/7.
//

import Foundation

public extension NSObject{
    class var nameOfClass: String {
        return NSStringFromClass(self).components(separatedBy: ".").last!
    }
    
    var nameOfClass: String{
        return NSStringFromClass(self.classForCoder).components(separatedBy: ".").last!
    }
}
