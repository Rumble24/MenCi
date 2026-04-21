//
//  DMDurationView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/6.
//

import UIKit

class DMDurationView: UIView {
    
    var duration: Int? {
        didSet {
            titleLabel.text = "\(duration ?? 0)”"
        }
    }
    
    var imgs:[UIImage] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        
        layer.cornerRadius = 9
        layer.masksToBounds = true
        backgroundColor = UIColor(hexString: "#3BAEF9", alpha: 0.2)
        
        addSubview(titleLabel)
        addSubview(gifImgView)
        addSubview(image)

        image.contentMode = .scaleAspectFit
        image.layer.masksToBounds = true

        image.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(6)
            make.centerY.equalToSuperview()
            make.width.equalTo(11 * 1.5)
            make.height.equalTo(8 * 1.5)
        }
        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(38)
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().offset(-6)
        }
        gifImgView.snp.makeConstraints { make in
            make.edges.equalTo(image)
        }
        
        imgs.append(UIImage(named: "voice0.jpg")!)
        imgs.append(UIImage(named: "voice1.jpg")!)
        imgs.append(UIImage(named: "voice2.jpg")!)
        
        // 设置imageView的属性
        gifImgView.animationImages = imgs
        gifImgView.animationDuration = 1
        gifImgView.animationRepeatCount = 0
        
        gifImgView.isHidden = true
        
        gifImgView.isUserInteractionEnabled = false
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func play() {
        gifImgView.isHidden = false
        image.isHidden = true
        
        // 开始播放
        gifImgView.startAnimating()
        
    }

    func pause() {
        
        // 开始播放
        gifImgView.stopAnimating()
        
        gifImgView.isHidden = true
        image.isHidden = false
        
    }
    
    lazy var image = UIImageView(loacalImageStr: "voice2.jpg")
    lazy var gifImgView = UIImageView()
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(hexString: "#5390BC")
        label.font = .systemFont(ofSize: 10)
        label.textAlignment = .center
        return label
    }()
}
