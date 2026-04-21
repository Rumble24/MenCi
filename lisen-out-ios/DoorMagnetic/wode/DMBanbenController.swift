//
//  DMBanbenController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/28.
//

import UIKit

class DMBanbenController: DMBaseController {

    var model:DMFirmwareModel? {
        didSet {
            versionLabel.text = "\(model?.versionNumber ?? "0")"
            contentLabel.text = model?.introduce
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        addBgView()
        title = "me_about_version".localized
        
        headerImage.image = UIImage(named: "default_header")

        view.addSubview(headerImage)
        view.addSubview(versionLabel)
        
        view.addSubview(titleLabel)
        view.addSubview(contentLabel)

        headerImage.snp.makeConstraints { (maker) in
            maker.top.equalTo(view.snp.top).offset(kNaviHeight + 46)
            maker.centerX.equalToSuperview()
            maker.width.height.equalTo(80)
        }
        versionLabel.snp.makeConstraints { (maker) in
            maker.top.equalTo(headerImage.snp.bottom).offset(8)
            maker.centerX.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints { (maker) in
            maker.top.equalTo(versionLabel.snp.bottom).offset(34)
            maker.leading.equalToSuperview().offset(16)
        }
        contentLabel.snp.makeConstraints { (maker) in
            maker.top.equalTo(titleLabel.snp.bottom).offset(34)
            maker.leading.equalToSuperview().offset(28)
        }
    }
    
    private lazy var headerImage = UIImageView()
    private lazy var versionLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "login_get_code".localized
        label.textAlignment = isArabian() ? .left : .right
        return label
    }()

    private var titleLabel = UILabel(text: "• " + "me_about_update_title".localized, font: .italicBoldFont(ofSize: 18), textColor: DM5390BC)
    private var contentLabel = UILabel(font: .systemFont(ofSize: 15), textColor: DM5390BC)

}
