//
//  DMBaseCollectionCell.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/29.
//

import UIKit

class DMBaseCollectionCell: UICollectionViewCell {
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
