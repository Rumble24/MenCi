//
//  DMTextCollectionCell.swift
//  DoorMagnetic
//
//  Created by jingwei on 2024/1/2.
//

import UIKit

class DMTextCollectionCell: UICollectionViewCell {
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.shadowOffset = CGSize(width: -5, height: -3)
        contentView.layer.shadowOpacity = 1;
        contentView.layer.shadowRadius = 1;
        contentView.layer.cornerRadius = 5;
        contentView.layer.masksToBounds = false
        contentView.backgroundColor = .white
        contentView.layer.shadowColor = UIColor.init(white: 1, alpha: 0.26).cgColor
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
