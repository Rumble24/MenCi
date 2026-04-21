//
//  DMDeviceInfoView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/10.
//

import UIKit

class DMDeviceInfoView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)

        addSubview(nameLabel)
        addSubview(recordLabel)
        addSubview(line)
        
        nameLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(20)
        }
        recordLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().offset(-20)
        }
        line.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.height.equalTo(1)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = .boldSystemFont(ofSize: 18)
        label.textAlignment = isArabian() ? .right : .left
        return label
    }()
    lazy var recordLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = .boldSystemFont(ofSize: 12)
        label.textAlignment = isArabian() ? .left : .right
        return label
    }()
    lazy var line = UIView(bgColor: UIColor(hexString: "#5390BC", alpha: 0.3))
}
