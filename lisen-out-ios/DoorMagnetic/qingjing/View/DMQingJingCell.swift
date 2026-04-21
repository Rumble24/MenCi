//
//  DMQingJingCell.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/29.
//

import UIKit

class DMQingJingCell: DMBaseCollectionCell {
    
    var model: DMVoiceTypeModel? {
        didSet {
            if let name = model?.tscene?.name {
                self.titleLabel.text = name
            } else {
                self.titleLabel.text = model?.name
            }
            self.image.setImageWithUrlStr(url: model?.img)
            
            if let id = self.model?.tscene?.id {
                deleteBtn.isHidden = false
            } else {
                deleteBtn.isHidden = true
            }
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        contentView.addSubview(image)
        contentView.addSubview(titleLabel)
        contentView.addSubview(deleteBtn)

        // 图片大小 不一样
        image.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(12)
            make.centerY.equalToSuperview()
            make.height.width.equalTo(46)
        }
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(image.snp.trailing).offset(12)
            make.trailing.equalToSuperview().offset(-12)
        }
        
        deleteBtn.snp.makeConstraints { make in
            make.width.height.equalTo(30)
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    lazy var image = UIImageView(loacalImageStr: "yuyin_default")
    lazy var titleLabel = UILabel(font: .systemFont(ofSize: 18), textColor: DM0F0F0F, textAlignment: .center)
    lazy var deleteBtn = UIButton(
        imageStr: "delete",
        target: self, action: #selector(deleteBtnAction)
    )
    
    @objc func deleteBtnAction() {
        IDDialog.id_show(msg: "scene_delete_tip".localized, leftActionTitle: "comm_no".localized, rightActionTitle: "comm_yes".localized) {
        } rightHandler: {
            guard let id = self.model?.tscene?.id else { return }
            let url = getDeleteScene + "\(id)"
            DMNetManager.shared.get(url, params: nil) { data in
                if let model = DMBaseModel.deserialize(from: data) {
                    if model.success == true {
                        NotificationCenter.default.post(name: Notification.Name(kCreateScence), object: nil,userInfo: nil)
                    }
                }
            } failure: { error in
                
            }
        }
    }
}

