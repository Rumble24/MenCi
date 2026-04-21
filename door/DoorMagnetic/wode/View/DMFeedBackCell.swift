//
//  DMFeedBackCell.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/18.
//

import UIKit

class DMFeedBackCell: UICollectionViewCell {
    
    var deleteAction: (() -> ())?

    override init(frame: CGRect) {
        super.init(frame: frame)
        
        imageView.contentMode = .scaleAspectFill
        imageView.layer.masksToBounds = true
        
        deleteBtn.imageView?.contentMode = .scaleToFill
        
        contentView.addSubview(imageView)
        contentView.addSubview(deleteBtn)

        
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        deleteBtn.snp.makeConstraints { make in
            make.trailing.top.equalToSuperview()
            make.width.height.equalTo(40)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    lazy var imageView = UIImageView()
    lazy var deleteBtn = UIButton(imageStr: "feedback_x", target: self, action: #selector(deleteBtnAction))
    
    @objc
    func deleteBtnAction() {
        deleteAction?()
    }
}
