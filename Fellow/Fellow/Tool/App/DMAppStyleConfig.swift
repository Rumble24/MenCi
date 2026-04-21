//
//  DMAppStyleConfig.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/30.
//

import Foundation

class DMAppStyleConfig: NSObject {
    static let shared = DMAppStyleConfig()

    var hiddenNavArr:NSArray = []
    var whiteNavArr:NSArray = []
    var translucentNoArr:NSArray = []
    
    func getHiddenNavigationBarArr() -> NSArray {
        if self.hiddenNavArr.count == 0 {
            let data = NSData.init(contentsOfFile: Bundle.main.path(forResource: "DMNavBarHidden.json", ofType: nil)!)
            do {
                self.hiddenNavArr = try (JSONSerialization.jsonObject(with: data! as Data, options: .allowFragments) as? NSArray)!
                return self.hiddenNavArr
            } catch {
                return self.hiddenNavArr
            }
        } else {
            return self.hiddenNavArr
        }
    }
    
    func getStatusBarWhiteArr() -> NSArray {
        if self.whiteNavArr.count == 0 {
            let data = NSData.init(contentsOfFile: Bundle.main.path(forResource: "DMStatusBarWhite.json", ofType: nil)!)
            do {
                self.whiteNavArr = try (JSONSerialization.jsonObject(with: data! as Data, options: .allowFragments) as? NSArray)!
                return self.whiteNavArr
            } catch {
                return self.whiteNavArr
            }
        } else {
            return self.whiteNavArr
        }
    }
    
    func getBarTranslucentNoArr() -> NSArray {
        if self.translucentNoArr.count == 0 {
            let data = NSData.init(contentsOfFile: Bundle.main.path(forResource: "DMBarTranslucentNo.json", ofType: nil)!)
            do {
                self.translucentNoArr = try (JSONSerialization.jsonObject(with: data! as Data, options: .allowFragments) as? NSArray)!
                return self.translucentNoArr
            } catch {
                return self.translucentNoArr
            }
        } else {
            return self.translucentNoArr
        }
    }
    
}
