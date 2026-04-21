//
//  DMSearchFailToast.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/10.
//

import UIKit

class DMSearchFailToast: SLPopBaseView {
    
    var bindingDevice: (() -> ())?
    

    override var style: SLPopContainerStyle {
        return .alert
    }


    override func setInterFace() {
        super.setInterFace()

        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 12
        contentView.layer.masksToBounds = true

        titleLabel.numberOfLines = 0
        
        contentView.addSubview(bgImage)
        contentView.addSubview(closeBtn)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(bottomBtn)


        bgImage.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        closeBtn.snp.makeConstraints { (make) in
            make.size.equalTo(12 + 14)
            make.top.equalToSuperview()
            make.trailing.equalToSuperview()
        }

        titleLabel.snp.makeConstraints { (make) in
            make.top.equalToSuperview().offset(150)
            make.leading.equalToSuperview().offset(24)
            make.trailing.equalToSuperview().offset(-24)
        }
        subtitleLabel.snp.makeConstraints { (make) in
            make.top.equalToSuperview().offset(180)
            make.leading.equalToSuperview().offset(24)
            make.trailing.equalToSuperview().offset(-24)
        }
        
        bottomBtn.snp.makeConstraints { (make) in
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().offset(-16)
            make.width.equalTo(112)
            make.height.equalTo(40)
        }
        preferredContentSize = CGSize(width: 230, height: 284)

        layoutIfNeeded()
    }

     lazy var bgImage = UIImageView(loacalImageStr: "main_search_fail")

    private lazy var closeBtn: UIButton = {
        let btn = UIButton(imageStr: "main_search_fail_close")
        btn.addTarget(self, action: #selector(closeBtnAction), for: .touchUpInside)
        return btn
    }()

    lazy var titleLabel = UILabel(text: "main_search_device_fail".localized ,font: .boldSystemFont(ofSize: 15), textColor: DM5390BC, textAlignment: .center)
    lazy var subtitleLabel = UILabel(text: "main_search_device_fail_subtitle".localized,font: UIFont.systemFont(ofSize: 15), textColor: DM5390BC, textAlignment: .center)

    lazy var bottomBtn: UIButton = {
        let btn = UIButton(title: "main_search_device_again".localized, titleColor: .white, font: UIFont.systemFont(ofSize: 13), bgColor: .white, cornerRadius: 5)
        btn.backgroundColor = DM5390BC
        btn.addTarget(self, action: #selector(bottomBtnAction), for: .touchUpInside)
        return btn
    }()

    @objc private func closeBtnAction() {
        self.dismiss()
    }

    @objc private func bottomBtnAction() {
        bindingDevice?()
        dismiss()
    }
}
