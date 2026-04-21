//
//  DMTextField.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/7.
//

import UIKit

class DMTextField: UITextField {

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.shadowOffset = CGSize(width: -5, height: -3)
        layer.shadowOpacity = 1;
        layer.shadowRadius = 1;
        layer.cornerRadius = 5;
        layer.masksToBounds = false
        backgroundColor = .white
        layer.shadowColor = UIColor.init(white: 1, alpha: 0.26).cgColor
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}
