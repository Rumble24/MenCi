//
//  DMRecordVoiceView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/17.
//

import UIKit

class DMRecordVoiceView: UIView {

    var chooseResult: ((DMVoiceModel?) -> Void)?

    var data: [DMVoiceModel] = []

    var num:Int = 0
    private var isRecorded = false
    private var isPlayRecord = false
    
    lazy var bottomH = 22 + 30 + 22 + 30 + 100 + 10 + 22 + kAdaptTabHeight
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        recordImg.image = UIImage(named: "record")

        addSubview(collectionView)
        addSubview(bottomView)
        bottomView.addSubview(againBtn)
        bottomView.addSubview(saveBtn)
        bottomView.addSubview(tipLab)


        bottomView.addSubview(progressView)
        bottomView.addSubview(recordBtn)
        bottomView.addSubview(recordImg)
        bottomView.addSubview(timeLab)
        
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalTo(bottomView.snp.top)
        }
        bottomView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(bottomH)
            make.bottom.equalToSuperview()
        }
        
        againBtn.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.height.equalTo(22)
            make.width.equalTo(100)
            make.top.equalToSuperview().offset(15)
        }
        saveBtn.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(22)
            make.width.equalTo(100)
            make.top.equalToSuperview().offset(15)
        }
        
        tipLab.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(saveBtn.snp.bottom).offset(15)
            make.height.equalTo(22)
            make.width.equalTo(100)
        }
        
        progressView.snp.makeConstraints { make in
            make.top.equalTo(tipLab.snp.bottom).offset(15)
            make.centerX.equalToSuperview()
            make.height.equalTo(110)
            make.width.equalTo(110)
        }
        recordBtn.snp.makeConstraints { make in
            make.center.equalTo(progressView)
            make.height.equalTo(100)
            make.width.equalTo(100)
        }
        recordImg.snp.makeConstraints { make in
            make.center.equalTo(recordBtn)
            make.width.height.equalTo(40)
        }
        timeLab.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(recordBtn.snp.bottom).offset(10)
        }
        
        DMAudioRecordManager.shared.recordFail = {
            self.isRecorded = false
        }
        DMAudioRecordManager.shared.recordProgress = { time in
            print("recordProgress  \(time)")
            self.timeLab.text = "00:0\(Int(time))"
            self.progressView.setProgress(Int(time * 100))
        }
        DMAudioPlayer.shared.playingBlock = { time, pregress in
            print("playingBlock  \(time)  \(pregress)")
            self.timeLab.text = "00:0\(Int(time))"
            self.progressView.setProgress(Int(time / pregress * 1000))
        }
        DMAudioPlayer.shared.completePlayBlock = { state in
            self.recordImg.image = UIImage(named: "record_play")
        }
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    lazy var collectionView : UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: kScreenWidth-16-16, height: 100)
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame:.zero, collectionViewLayout: layout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        //collectionView.layer.masksToBounds = false
        collectionView.register(DMChooseVoiceCell.self, forCellWithReuseIdentifier: "DMChooseVoiceCell")
        return collectionView
    }()
    
    lazy var bottomView = UIView(bgColor: UIColor.white)
    lazy var recordImg = UIImageView()
    lazy var againBtn = UIButton(
        title: "record_pop_again".localized,
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 12),
        bgColor: UIColor(hexString: "#5390BC", alpha: 0.2),
        cornerRadius: 11,
        target: self, action: #selector(againBtnAction)
    )
    lazy var saveBtn = UIButton(
        title: "comm_yes".localized,
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 12),
        bgColor: UIColor(hexString: "#5390BC", alpha: 0.2),
        cornerRadius: 11,
        target: self, action: #selector(saveBtnAction)
    )
    lazy var tipLab = UILabel(text: "record_pop_tip".localized ,font: .boldSystemFont(ofSize: 15), textColor: DM5390BC)

    lazy var progressView = DMCircleProgressView()
    lazy var recordBtn: UILabel = {
        let lab = UILabel()

        lab.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(recordTapAction))
        lab.addGestureRecognizer(tap)
        
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(recordLongPressAction(_:)))
        longPress.minimumPressDuration = 1.0
        lab.addGestureRecognizer(longPress)
        
        return lab
    }()
    lazy var timeLab = UILabel(text: "00:00" ,font: .boldSystemFont(ofSize: 15), textColor: DM5390BC)

    
    @objc func againBtnAction() {
        DMAudioRecordManager.shared.reset()
        self.progressView.setProgress(0)
        isRecorded = false
        recordImg.image = UIImage(named: "record")
    }
    @objc func recordTapAction() {
        if isRecorded == false {
            return
        }
        DMAudioRecordManager.shared.play()
        self.recordImg.image = UIImage(named: "record_pause")
    }
    @objc func recordLongPressAction(_ sender:UILongPressGestureRecognizer) {
        if isRecorded == true && DMAudioRecordManager.shared.recorder?.isRecording == false { return }
        if sender.state == .began {
            isRecorded = true
            DMAudioRecordManager.shared.record()
        } else if sender.state == .ended {
            self.timeLab.text = "00:00"
            self.progressView.setProgress(0)
            DMAudioRecordManager.shared.stop()
            recordImg.image = UIImage(named: "record_play")
        }
    }
}

extension DMRecordVoiceView {
    @objc func saveBtnAction() {
        IDDialog.id_showInput(msg: "", leftActionTitle: "comm_no".localized, rightActionTitle: "comm_yes".localized, rightHandler:  { str in
            if str.count == 0 {
                return
            }
            DMNetManager.shared.upload(cafUrl: DMAudioRecordManager.shared.getRecordUrl()) { model in
                if let fileName = model?.fileName {
                    self.requestAddVoice(name: str, fileName: fileName)
                }
            } failure: { error in
                
            }
        })
    }
    // 开始 修改快捷录音
    private func requestAddVoice(name: String, fileName: String) {
        let params: [String : Any] = [
            "name": name,
            "path": fileName,
            "userid": DMAccountManager.shared.user?.userId ?? 0
        ]
        DMNetManager.shared.post(postAddVoice, params: params) { dic in
            if let result = DMAddVoiceDataModel.deserialize(from: dic) {
                if let model = result.data {
                    self.data.append(model)
                    self.collectionView.reloadData()
                }
            }
        } failure: { error in
            
        }
    }
    
    
}


extension DMRecordVoiceView: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMChooseVoiceCell", for: indexPath) as! DMChooseVoiceCell
        cell.model = data[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        for item in data {
            item.isSelected = false
        }
        data[indexPath.row].isSelected = true
        self.collectionView.reloadData()
        
        DMAudioPlayer.shared.pause()
        
        self.chooseResult?(data[indexPath.row])
    }
}
