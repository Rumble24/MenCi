//
//  DMMeCell.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/6.
//

import UIKit


class DMMeCell: DMBaseCollectionCell {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        rowImage.image = UIImage.flipped(name: "me_arrow")
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(subLabel)
        contentView.addSubview(rowImage)
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(18)
            make.centerY.equalToSuperview()
        }
        subLabel.snp.makeConstraints { make in
            make.leading.equalTo(titleLabel.snp.trailing)
            make.trailing.equalTo(rowImage.snp.leading).offset(-6)
            make.centerY.equalToSuperview()
        }
        rowImage.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-18)
            make.centerY.equalToSuperview()
            make.width.equalTo(11)
            make.height.equalTo(19)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = .mediumFont(ofSize: 18)
        label.textAlignment = isArabian() ? .right : .left
        return label
    }()
    lazy var subLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = .systemFont(ofSize: 12)
        label.textAlignment = isArabian() ? .left : .right
        return label
    }()
    lazy var rowImage = UIImageView()

}
