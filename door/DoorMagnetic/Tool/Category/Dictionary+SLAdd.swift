//
//  Dictionary+SLAdd.swift
//  StarLive
//
//  Created by shareit on 2021/2/4.
//

import Foundation

extension Dictionary {
    
    func toJsonString() -> String? {
        guard let data = try? JSONSerialization.data(withJSONObject: self,
                                                     options: []) else {
            return nil
        }
        guard let str = String(data: data, encoding: .utf8) else {
            return nil
        }
        return str
     }
}
