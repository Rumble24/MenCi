//
//  Array+SLAdd.swift
//  StarLive
//
//  Created by rumble on 2021/3/22.
//

import Foundation

extension Array {
    
    /// 根据 数组 截取 指定个数返回 多个数组的集合
    func splitArray(subSize: Int) -> [[Any]] {
        var arr: [[Any]] = []

        if self.count == 0 || subSize == 0 {
            return arr
        }
        //  数组将被拆分成指定长度数组的个数
        let count = self.count  % subSize == 0 ? (self.count  / subSize) : (self.count  / subSize + 1)
        //  用来保存指定长度数组的可变数组对象
        
        //利用总个数进行循环，将指定长度的元素加入数组
        for i in 0..<count {
            //数组下标
            let index: Int = i * subSize
            //保存拆分的固定长度的数组元素的可变数组
            var arr1: [Any] = []
            //移除子数组的所有元素
            arr1.removeAll()
            
            var j: Int = index
            //将数组下标乘以1、2、3，得到拆分时数组的最大下标值，但最大不能超过数组的总大小
            while j < subSize * (i + 1) && j < self.count  {
                arr1.append(self[j])
                j += 1
            }
            //将子数组添加到保存子数组的数组中
            arr.append(arr1)
        }
        
        return arr
    }
}
