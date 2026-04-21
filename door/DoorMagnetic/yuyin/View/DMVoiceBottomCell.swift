//
//  DMVoiceBottomCell.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/29.
//

import UIKit

class DMVoiceBottomCell: DMBaseCollectionCell {
    
    var deleteSuccess: (() -> ())?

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
            
            self.durationView.duration = model?.duration
            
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
        
        deleteBtn.isHidden = true
        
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
        contentView.addSubview(deleteBtn)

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
            make.width.lessThanOrEqualTo((kScreenWidth - 16 - 16 - 10 - 68 - 16 - 16) / 2.0)
        }
        remarkLabel.snp.makeConstraints { make in
            make.bottom.equalTo(image).offset(2)
            make.leading.equalTo(subTitleLabel.snp.trailing).offset(16)
            make.width.lessThanOrEqualTo((kScreenWidth - 16 - 16 - 10 - 68 - 16 - 16) / 2.0)
        }
        playBtn.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(44)
            make.width.equalTo(10 + 10 + "voice_play".localized.width(font: UIFont.mediumFont(ofSize: 15)))
            make.trailing.equalToSuperview().offset(-26)
            make.height.equalTo(22)
        }
        deleteBtn.snp.makeConstraints { make in
            make.width.height.equalTo(30)
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        NotificationCenter.default.addObserver(self, selector: #selector(audioPlay), name: Notification.Name(kAudioPlay), object: nil)
        
        
        subTitleLabel.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(clickOtherBtn))
        subTitleLabel.addGestureRecognizer(tap)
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
    lazy var deleteBtn = UIButton(
        imageStr: "delete",
        target: self, action: #selector(deleteBtnAction)
    )
    @objc func deleteBtnAction() {
        IDDialog.id_show(msg: "scene_delete_tip".localized, leftActionTitle: "comm_no".localized, rightActionTitle: "comm_yes".localized) {
        } rightHandler: {
            let url = getDeleteVoice + "\(self.model?.id ?? 0)"
            DMNetManager.shared.get(url, params: nil) { dic in
                if let model = DMAddVoiceDataModel.deserialize(from: dic) {
                    if model.success == true  {
                        self.deleteSuccess?()
                    }  else if let msg = model.msg {
                        IDToast.id_show(msg: msg)
                    }
                } else {
                    IDToast.id_show(msg: "comm_failure".localized)
                }
            } failure: { error in
                IDToast.id_show(msg: "comm_failure".localized)
            }
        }
    }
}

extension DMVoiceBottomCell {
    @objc func clickOtherBtn() {
        let vc = DMVoiceTypeController()
        let TypeModel = DMVoiceTypeModel()
        TypeModel.id = Int(model?.createBy ?? "0")
        TypeModel.name = model?.primaryName
        vc.model = TypeModel
        UIViewController.pushViewController(vc, animated: true)
    }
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
