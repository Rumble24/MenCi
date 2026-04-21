//
//  DMChooseVoiceCell.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/17.
//

import UIKit

class DMChooseVoiceCell: DMBaseCollectionCell {
    
    var sceneVoiceId: Int?
    var model: DMVoiceModel? {
        didSet {
            self.titleLabel.text = model?.name
            if let primaryName = model?.primaryName {
                self.subTitleLabel.text = " " + primaryName + "  "
            }
            if let remark = model?.remark {
                self.remarkLabel.isHidden = false
                self.remarkLabel.text = " " + remark + "  "
            } else {
                self.remarkLabel.isHidden = true
            }
            self.durationView.duration = model?.duration
            
            if model?.primaryName == nil && model?.remark == nil {
                durationView.snp.remakeConstraints { make in
                    make.bottom.equalTo(image).offset(4)
                    make.leading.equalTo(image.snp.trailing).offset(16)
                    make.height.equalTo(18)
                }
            } else {
                durationView.snp.remakeConstraints { make in
                    make.centerY.equalTo(image)
                    make.leading.equalTo(image.snp.trailing).offset(16)
                    make.height.equalTo(18)
                }
            }
            
            if let id = model?.id, let voiceId = sceneVoiceId {
                if id == voiceId {
                    model?.isSelected = true
                }
            }
            
            if model?.isSelected == true {
                chooseImage.image = UIImage(named: "choose_voice_selected")
            } else {
                chooseImage.image = UIImage(named: "choose_voice_normal")
            }
            
            guard let path = model?.path else {
                return
            }
            let playUrl = DMDomin + path
            if playUrl == DMAudioPlayer.shared.audioPath {
                playBtn.isSelected = true
            }
            
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        remarkLabel.layer.borderColor = DM5390BC.cgColor
        remarkLabel.layer.borderWidth = 1

        playBtn.backgroundColor = UIColor(hexString: "#5390BC", alpha: 0.2)
        playBtn.setTitle("voice_pause".localized, for: .selected)

        contentView.addSubview(image)
        contentView.addSubview(titleLabel)
        contentView.addSubview(durationView)
        contentView.addSubview(subTitleLabel)
        contentView.addSubview(remarkLabel)
        contentView.addSubview(playBtn)
        contentView.addSubview(chooseImage)

        image.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
            make.centerY.equalToSuperview()
            make.height.width.equalTo(68)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(image).offset(-2)
            make.leading.equalTo(image.snp.trailing).offset(16)
            make.trailing.equalToSuperview().offset(-16)
        }
        durationView.snp.makeConstraints { make in
            make.centerY.equalTo(image)
            make.leading.equalTo(image.snp.trailing).offset(16)
            make.height.equalTo(18)
        }
        subTitleLabel.snp.makeConstraints { make in
            make.bottom.equalTo(image).offset(2)
            make.leading.equalTo(image.snp.trailing).offset(16)
        }
        remarkLabel.snp.makeConstraints { make in
            make.bottom.equalTo(image).offset(2)
            make.leading.equalTo(subTitleLabel.snp.trailing).offset(16)
            make.trailing.lessThanOrEqualTo(contentView).offset(-2)
        }
        playBtn.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(44)
            make.width.equalTo(10 + 10 + "voice_play".localized.width(font: UIFont.mediumFont(ofSize: 15)))
            make.trailing.equalToSuperview().offset(-54)
            make.height.equalTo(22)
        }
        chooseImage.snp.makeConstraints { make in
            make.width.height.equalTo(20)
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().offset(-10)
        }
        NotificationCenter.default.addObserver(self, selector: #selector(audioPlay), name: Notification.Name(kAudioPlay), object: nil)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    lazy var image = UIImageView(loacalImageStr: "yuyin_default")
    lazy var titleLabel = UILabel(font: .systemFont(ofSize: 18), textColor: DM0F0F0F)
    lazy var durationView = DMDurationView()
    lazy var subTitleLabel = UILabel(font: .systemFont(ofSize: 15), textColor: .white, textAlignment: .center, bgColor: DM5390BC, cornerRadius: 4)
    lazy var remarkLabel = UILabel(font: .systemFont(ofSize: 15), textColor: DM5390BC, textAlignment: .center, bgColor: .white, cornerRadius: 4)
    lazy var playBtn = UIButton(
        title: "voice_play".localized,
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 12),
        cornerRadius: 11,
        target: self, action: #selector(playBtnAction)
    )
    private lazy var chooseImage = UIImageView(loacalImageStr: "password_hold")
}

extension DMChooseVoiceCell {
    @objc func audioPlay() {
        guard let path = model?.path else {
            return
        }
        let playUrl = DMDomin + path
        let isEqual = playUrl == DMAudioPlayer.shared.audioPath
        if isEqual == false {
            playBtn.isSelected = false
            durationView.pause()
        }
    }
    @objc func playBtnAction() {
        playBtn.isSelected = !playBtn.isSelected
        guard let path = model?.path else {
            return
        }
        let playUrl = DMDomin + path
        let isEqual = playUrl == DMAudioPlayer.shared.audioPath
        if playBtn.isSelected {
            if isEqual {
                DMAudioPlayer.shared.play()
            } else {
                DMAudioPlayer.shared.playWithPath(path: playUrl)
            }
            durationView.play()
        } else {
            DMAudioPlayer.shared.pause()
            durationView.pause()
        }
    }
}
