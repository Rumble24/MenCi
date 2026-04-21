//
//  DMMainBottomCell.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/29.
//
/*
 点击：天气模式
 告警
 */
import UIKit
import MarqueeLabel

class DMMainSceneCell: UICollectionViewCell {
    
    let tianqiColor = UIColor(hexString: "#C070FA")
    let xianhaoColor = UIColor(hexString: "#3AC7FF")
    let gaojingColor = UIColor(hexString: "#FFBA00")
    let luyinColor = UIColor(hexString: "#40BCC1")
    
    var model: DMDeviceModel?

    var needReloadData: (() -> ())?
    
    // "classification": "0",// 模式标识（0:天气模式、1:限号模式、2：告警模式、3：快捷录音）
    var scene: DMDeviceSceneModel? {
        didSet {
            if scene?.classification == "0" {
                remarkLabel.text = "main_weather".localized
                iconImage.image = UIImage(named: "main_tianqi_icon")
                uiSwitch.onTintColor = tianqiColor
                setImage.image = UIImage(named: "main_detail_tianqi")
                uiSwitch.isOn = model?.weatherState == "0"
            }
            else if scene?.classification == "1" {
                remarkLabel.text = "限号"
                iconImage.image = UIImage(named: "main_xianhao_icon")
                uiSwitch.onTintColor = xianhaoColor
                setImage.image = UIImage(named: "main_detail_xianhao")
                uiSwitch.isOn = model?.limitNumberState == "0"
            }
            else if scene?.classification == "2" {
                remarkLabel.text = "main_alarm".localized
                iconImage.image = UIImage(named: "main_warning_icon")
                uiSwitch.onTintColor = gaojingColor
                setImage.image = UIImage(named: "main_detail_gaojing")
                uiSwitch.isOn = model?.alarmState == "0"
            }
            else if scene?.classification == "3" {
                remarkLabel.text = "main_quick_recording".localized
                iconImage.image = UIImage(named: "main_record_icon")
                uiSwitch.onTintColor = luyinColor
                setImage.image = UIImage(named: "main_detail_luyin")
                uiSwitch.isOn = model?.quickRecording == "0"
            }
        }
    }
       
    // 弹窗
    @objc func setImageAction() {
        if scene?.classification == "0" {
            let _ = DMChooseAddressPopView.showChooseAddressPopView(scene: scene, model: model)
        }
        else if scene?.classification == "1" {
            let _ = DMChooseAddressPopView.showChooseAddressPopView(scene: scene, model: model, isWeater: false)
        }
        else if scene?.classification == "2" {
            let _ = DMChooseTimePopView.showChooseTimePopView(scene: scene, device: model)
        }
        else if scene?.classification == "3" {
            let popView = DMRecordAudioPopView.showRecordAudioPopView(model: model)
            popView.setSuccess = {
                self.needReloadData?()
            }
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
                
        contentView.addSubview(iconImage)
        contentView.addSubview(remarkLabel)
        contentView.addSubview(uiSwitch)
        contentView.addSubview(setImage)
        
        contentView.addSubview(switchBtn)
        
        uiSwitch.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        uiSwitch.isUserInteractionEnabled = false

        iconImage.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(32)
            make.width.height.equalTo(38)
        }
        remarkLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(iconImage.snp.trailing).offset(12)
        }
        uiSwitch.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalTo(setImage.snp.leading).offset(-16)
        }
        setImage.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().offset(-32)
            make.width.height.equalTo(26)
        }
        switchBtn.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.trailing.leading.equalTo(uiSwitch)
        }
        
        switchBtn.addTarget(self, action: #selector(switchBtnAction), for: .touchUpInside)
        
        setImage.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(setImageAction))
        setImage.addGestureRecognizer(tap)
        
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var iconImage = UIImageView(loacalImageStr: "")
    var remarkLabel = UILabel(font: .systemFont(ofSize: 16), textColor: DM030303)
    var uiSwitch = UISwitch()
    var switchBtn = UIButton()
    var setImage = UIImageView(loacalImageStr: "main_detail_tianqi")
    
    @objc func switchBtnAction() {
        if uiSwitch.isOn == false {
            if scene?.classification == "0" {
                if model?.alarmState == "0" {
                    IDDialog.id_show(msg: "main_alarm_close_tip".localized, leftActionTitle: nil, rightActionTitle: "comm_yes".localized, rightHandler:  {
                    })
                    return
                } else if model?.quickRecording == "0" {
                    IDDialog.id_show(msg: "main_recording_close_tip".localized, leftActionTitle: nil, rightActionTitle: "comm_yes".localized, rightHandler:  {
                    })
                    return
                } else {
                    model?.weatherState = "0"
                }
            }
            else if scene?.classification == "1" {
                if model?.alarmState == "0" {
                    IDDialog.id_show(msg: "main_alarm_close_tip".localized, leftActionTitle: nil, rightActionTitle: "comm_yes".localized, rightHandler:  {
                    })
                    return
                } else if model?.quickRecording == "0" {
                    IDDialog.id_show(msg: "main_recording_close_tip".localized, leftActionTitle: nil, rightActionTitle: "comm_yes".localized, rightHandler:  {
                    })
                    return
                } else {
                    model?.limitNumberState = "0"
                }
            }
            else if scene?.classification == "2" {
                if model?.quickRecording == "0" {
                    IDDialog.id_show(msg: "main_recording_close_tip".localized, leftActionTitle: nil, rightActionTitle: "comm_yes".localized, rightHandler:  {
                    })
                    return
                } else {
                    model?.weatherState = "1"
                    model?.limitNumberState = "1"
                    model?.alarmState = "0"
                    IDToast.id_show(msg: "main_alarm_tip".localized)
                }
            }
            else if scene?.classification == "3" {
                // 如果快捷录音为空时，打开开关时应该进入录音界面进行录音
                if (model?.getQuickRecordingScene()?.voiceId == nil) {
                    IDDialog.id_show(msg: "main_recording_tip".localized, leftActionTitle: nil, rightActionTitle: "main_recording".localized, rightHandler:  {
                        self.setImageAction()
                    })
                    return;
                }
                model?.weatherState = "1"
                model?.limitNumberState = "1"
                model?.alarmState = "1"
                model?.quickRecording = "0"
            }
            print("turn on the Switch")
        }else{
            if scene?.classification == "0" {
                model?.weatherState = "1"
            }
            else if scene?.classification == "1" {
                model?.limitNumberState = "1"
            }
            else if scene?.classification == "2" {
                model?.alarmState = "1"
            }
            else if scene?.classification == "3" {
                model?.quickRecording = "1"
            }
            print("turn off the Switch")
        }
        self.needReloadData?()
        postEditDeviceRequest()
    }
    
    private func postEditDeviceRequest() {
        guard let id = self.model?.id else { return }
        let params: [String : Any] = [
            "id": id,
            "weatherState": model?.weatherState ?? "1",
            "limitNumberState": model?.limitNumberState ?? "1",
            "alarmState": model?.alarmState ?? "1",
            "quickRecording": model?.quickRecording ?? "1"
        ]
        DMNetManager.shared.post(postEditDevice, params: params) { data in
            if let model = DMBaseModel.deserialize(from: data) {
                if model.success == true {
                    self.getDeviceListRequest()
                } else if model.msg != nil {
                    IDToast.id_show(msg: (model.msg)!)
                }
            }
        } failure: { error in
            
        }
    }
    
    // 需要重新请求数据。获取remark 然后赋值
    func getDeviceListRequest() {
        DMNetManager.shared.get(getDeviceList, params: nil) { data in
            if let model = DMDeviceListModel.deserialize(from: data) {
                if let list = model.data {
                    for item in list {
                        if self.model?.id == item.id {
                            self.model?.remark = item.remark
                            self.needReloadData?()
                        }
                    }
                }
            }
        } failure: { error in
            
        }
    }
}








class DMMainBottomCell: UICollectionViewCell {
    
    var model: DMDeviceModel? {
        didSet {
            addView.isHidden = model != nil
            
            titleLabel.text = model?.name
            remarkLabel.text = "  \(model?.remark ?? "")  "
            
            remarkLabel.animationDelay = 1
            remarkLabel.speed = .rate(30)
            
            muteBtn.isSelected = model?.muteState != "1"
            // var patternName: String?// 音量（80：低、90：中、100：高）
            let pattern = Int(model?.patternName ?? "0") ?? 0
            if pattern == 100 {
                rightBtnChoose()
            } else if pattern >= 90 {
                centerBtnChoose()
            } else {
                leftBtnChoose()
            }
            collectionView.reloadData()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        contentView.addSubview(bgView)
        bgView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(6)
            make.bottom.trailing.equalToSuperview().offset(-6)
        }
        
        createDetailsView()
        
        createAddView()
        
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private let bgView = DMBgView()
    private var addView = UIView(bgColor: .white, cornerRadius: 5)
    private var labaImage = UIImageView(loacalImageStr: "add_device_btn")
    private var addLabel = UILabel(text: "main_add_device".localized, font: .italicBoldFont(ofSize: 24), textColor: DM5390BC)
    
    
    private var titleLabel = UILabel(font: .italicBoldFont(ofSize: 20), textColor: DM5390BC)
    private var remarkView = UIView()
    private var remarkLabel = MarqueeLabel()
    
    private let centerView = UIView()
    // main_address_icon
    private lazy var muteBtn = UIButton(
        //imageStr: "main_voice_open",
        target: self, action: #selector(muteBtnAction)
    )
    // 39
    //
    private let btnsView = UIView(bgColor: .white, cornerRadius: 11, borderColor: DM5390BC, borderWidth: 1)
    private let colorView = UIView(bgColor: DM5390BC)
    private lazy var leftBtn = UIButton(
//        title: "低",
//        titleColor: UIColor.black,
//        font: UIFont.mediumFont(ofSize: 15),
        bgColor: .white,
        cornerRadius: 11,
        target: self, action: #selector(leftBtnAction)
    )
    private lazy var centerBtn = UIButton(
//        title: "中",
//        titleColor: UIColor.black,
//        font: UIFont.mediumFont(ofSize: 15),
        bgColor: .white,
        cornerRadius: 11,
        target: self, action: #selector(centerBtnAction)
    )
    private lazy var rightBtn = UIButton(
//        title: "高",
//        titleColor: UIColor.black,
//        font: UIFont.mediumFont(ofSize: 15),
        bgColor: .white,
        cornerRadius: 11,
        target: self, action: #selector(rightBtnAction)
    )
        
    // cell 就是 计算剩余的高度 然后 ➗
    lazy var collectionView : UICollectionView = {
        let collH = mainBottomH - 16 - 42 - 14 - 28 - 12 - 30
        let count: CGFloat = isZhLang() ? 4 : 3
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        layout.itemSize = CGSize(width: UIScreen.main.bounds.width - 80, height: floor(collH / count))
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.isScrollEnabled = false
        collectionView.register(DMMainSceneCell.self, forCellWithReuseIdentifier: "DMMainSceneCell")
        if #available(iOS 11.0, *) {
            collectionView.contentInsetAdjustmentBehavior = .never
        }
        return collectionView
    }()
        
    // 静音开关（0开 1关） 正常 是0  选中 是 关
    @objc func muteBtnAction() {
        muteBtn.isSelected = !muteBtn.isSelected
        let muteState = muteBtn.isSelected ? "0" : "1"
        model?.muteState = muteState
        guard let id = self.model?.id else { return }
        postEditDeviceRequest(params: ["muteState": muteState, "id": id])
    }
    // var patternName: String?// 音量（80：低、90：中、100：高）
    func leftBtnChoose() {
        colorView.isHidden = true
        btnsView.backgroundColor = .white
        leftBtn.backgroundColor = DM5390BC
        centerBtn.backgroundColor = .white
        rightBtn.backgroundColor = .white
    }
    func centerBtnChoose() {
        colorView.isHidden = false
        btnsView.backgroundColor = .white
        leftBtn.backgroundColor = DM5390BC
        centerBtn.backgroundColor = DM5390BC
        rightBtn.backgroundColor = .white
    }
    func rightBtnChoose() {
        colorView.isHidden = true
        btnsView.backgroundColor = DM5390BC
        leftBtn.backgroundColor = DM5390BC
        centerBtn.backgroundColor = DM5390BC
        rightBtn.backgroundColor = DM5390BC
    }
    
    @objc func leftBtnAction() {
        leftBtnChoose()
        model?.patternName = "80"
        guard let id = self.model?.id else { return }
        postEditDeviceRequest(params: ["patternName": "80", "id": id])
    }
    @objc func centerBtnAction() {
        centerBtnChoose()
        model?.patternName = "90"
        guard let id = self.model?.id else { return }
        postEditDeviceRequest(params: ["patternName": "90", "id": id])
    }
    @objc func rightBtnAction() {
        rightBtnChoose()
        model?.patternName = "100"
        guard let id = self.model?.id else { return }
        postEditDeviceRequest(params: ["patternName": "100", "id": id])
    }
    
    /*
     {
         "id":379,                         // 必填,主键
         "name":"111",                    // 设备名称
         "patternName": "90",            // 音量（80：低、90：中、100：高）
         "muteState": "1",               // 静音开关（0开 1关）
         "weatherState": "1",            // 天气状态（0开 1关）
         "limitNumberState": "1",        // 限号状态（0开 1关）
         "alarmState": "1",              // 告警状态（0开 1关）
         "quickRecording": "1"           // 快捷录音状态（0开 1关）
     }
     */
    func postEditDeviceRequest(params: [String : Any]) {
        DMNetManager.shared.post(postEditDevice, params: params) { data in
            if let model = DMBaseModel.deserialize(from: data) {
                if model.success == true {
                    
                } else if model.msg != nil {
                    IDToast.id_show(msg: (model.msg)!)
                }
            }
        } failure: { error in
            
        }
    }
}

extension DMMainBottomCell: UICollectionViewDelegate,UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if isZhLang() == false {
            return 3
        }
        return 4
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMMainSceneCell", for: indexPath) as! DMMainSceneCell
        cell.model = self.model
        if indexPath.row == 0 {
            cell.scene = getDMDeviceSceneModel(classification: "0")
        }
        else if indexPath.row == 1 {
            if isZhLang() {
                cell.scene = getDMDeviceSceneModel(classification: "1")
            } else {
                cell.scene = getDMDeviceSceneModel(classification: "2")
            }
        }
        else if indexPath.row == 2 {
            if isZhLang() {
                cell.scene = getDMDeviceSceneModel(classification: "2")
            } else {
                cell.scene = getDMDeviceSceneModel(classification: "3")
            }
        }
        else if indexPath.row == 3 {
            cell.scene = getDMDeviceSceneModel(classification: "3")
        }
        cell.needReloadData = { [weak self] in
            self?.collectionView.reloadData()
            self?.remarkLabel.text = "    \(self?.model?.remark ?? "")    "
        }
        return cell
    }
    
    // "classification": "0",// 模式标识（0:天气模式、1:限号模式、2：告警模式、3：快捷录音）
    func getDMDeviceSceneModel(classification: String) -> DMDeviceSceneModel? {
        if classification == "3" {
            let scenc = DMDeviceSceneModel()
            scenc.classification = "3"
            return scenc
        }
        guard let sceneList = self.model?.tsceneList else {
            return nil
        }
        for scenc in sceneList {
            if scenc.classification == classification {
                return scenc
            }
        }
        return nil
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
 
    }
}


extension DMMainBottomCell {
    
    /* mainBottomH - 16 - 20 - 14 - 28 - 12 - 33*/
    func createDetailsView() {
        // 可以滑动的
        remarkView.backgroundColor = .white
        remarkView.layer.shadowColor = UIColor(red: 0.61, green: 0.9, blue: 1, alpha: 0.46).cgColor
        remarkView.layer.shadowOffset = CGSize(width: 0, height: 0)
        remarkView.layer.shadowOpacity = 0.46
        remarkView.layer.shadowRadius = 3
        remarkView.layer.cornerRadius = 10;
        
        remarkLabel.font = .systemFont(ofSize: 16)
        remarkLabel.textColor = DM030303
        remarkLabel.textAlignment = .center

        //
        muteBtn.setImage(UIImage.flipped(name: "main_voice_close"), for: .selected)
        muteBtn.setImage(UIImage.flipped(name: "main_voice_open"), for: .normal)

        bgView.addSubview(titleLabel)
        bgView.addSubview(remarkView)
        remarkView.addSubview(remarkLabel)
        
        bgView.addSubview(collectionView)

        let tmpView = UIView()
        bgView.addSubview(tmpView)
        
        bgView.addSubview(centerView)
        centerView.addSubview(muteBtn)
        centerView.addSubview(btnsView)
        btnsView.addSubview(colorView)
        btnsView.addSubview(leftBtn)
        btnsView.addSubview(centerBtn)
        btnsView.addSubview(rightBtn)

        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.height.equalTo(20)
            make.centerX.equalToSuperview()
        }
        remarkView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(14)
            make.height.equalTo(28)
            make.width.equalTo(kScreenWidth - 80 - 120)
            make.centerX.equalToSuperview()
        }
        remarkLabel.snp.makeConstraints { make in
            make.height.equalTo(28)
            make.width.equalTo(kScreenWidth - 80 - 120 - 60)
            make.center.equalToSuperview()
        }
        
        let centerH = 30
        let btnH = 22
        centerView.snp.makeConstraints { make in
            make.top.equalTo(remarkLabel.snp.bottom).offset(12)
            make.height.equalTo(centerH)
            make.centerX.equalToSuperview()
        }
        muteBtn.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(2)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(42)
        }
        btnsView.snp.makeConstraints { make in
            make.leading.equalTo(muteBtn.snp.trailing).offset(8)
            make.trailing.equalToSuperview().offset(-2)
            make.centerY.equalToSuperview()
            make.height.equalTo(btnH)
        }
        leftBtn.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.centerY.equalToSuperview()
            make.height.equalTo(btnH)
            make.width.equalTo(40)
        }
        centerBtn.snp.makeConstraints { make in
            make.leading.equalTo(leftBtn.snp.trailing)
            make.centerY.equalToSuperview()
            make.height.equalTo(btnH)
            make.width.equalTo(40)
        }
        colorView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.trailing.equalTo(centerBtn.snp.trailing).offset(-11)
            make.centerY.equalToSuperview()
            make.height.equalTo(btnH)
        }
        rightBtn.snp.makeConstraints { make in
            make.leading.equalTo(centerBtn.snp.trailing)
            make.trailing.equalToSuperview()
            make.centerY.equalToSuperview()
            make.height.equalTo(btnH)
            make.width.equalTo(40)
        }
        
        
        collectionView.snp.makeConstraints { make in
            make.top.equalTo(centerView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        tmpView.snp.makeConstraints { make in
            make.centerY.equalTo(centerView)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(centerH + 10)
        }
        tmpView.isUserInteractionEnabled = true
        tmpView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tempTap)))
        
        centerView.isUserInteractionEnabled = true
        centerView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tempTap)))
    }
    @objc func tempTap() {
        print("tempTap")
    }
    
    func createAddView() {
        bgView.addSubview(addView)
        addView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        addView.addSubview(labaImage)
        addView.addSubview(addLabel)
        labaImage.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(35)
        }
        addLabel.snp.makeConstraints { make in
            make.top.equalTo(labaImage.snp.bottom).offset(8)
            make.centerX.equalToSuperview()
        }
        
        labaImage.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(addDeviceBtnAction))
        labaImage.addGestureRecognizer(tap)
    }
    @objc func addDeviceBtnAction() {
        UIViewController.pushViewController(DMAddDeviceController(), animated: true)
    }
}
