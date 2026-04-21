//
//  DMAddDeviceController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/7.
//
// 点击搜索设备 开始搜索蓝牙
// 获取wifi密码

import UIKit
import YYText
import CoreLocation

class DMAddDeviceController: DMBaseController {
    
    var connected = false
    var configureParams = false
    var latitude: CLLocationDegrees?
    var longitude: CLLocationDegrees?
    let locationManager = CLLocationManager()
    var imsi:String?
    
    var bindingDeviceSuccess: (() -> ())?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "main_binding_device".localized
        
        addSearchView()
        
        view.addSubview(bindingView)
        bindingView.backgroundColor = UIColor.dm_blendedColor(colors1: DMB4C8D6, colors2: .white, size: kScreenBounds.size)
        bindingView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(kNaviHeight - 1)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        bindingView.isHidden = true
        
        getLatitudeAndLongitude()
        
        bindingView.bindingDevice = { [weak self] in
            self?.bindingDevice()
        }
    }
    
    private var searchView = UIView()
    private var conLab1 = YYLabel()
    private var conImg1 = UIImageView(loacalImageStr: "main_binding_device1")
    
    private var conLab2 = YYLabel()
    private var conImg2 = UIImageView(loacalImageStr: "main_binding_device2")
    
    private var conLab3 = YYLabel()
    private var conImg3 = UIImageView(loacalImageStr: "main_binding_device2")
    private lazy var searchBtn = UIButton(title: "main_search_device".localized,
                                titleColor: .white,
                                font: UIFont.mediumFont(ofSize: 13),
                                bgColor: DM5390BC,
                                cornerRadius: 5,
                                target: self, action: #selector(searchDeviceBtnAction))
    
    private var bindingView = DMBindingDeviceView()
    private lazy var client:BlufiClient = {
        let _blufiClient = BlufiClient()
        _blufiClient.centralManagerDelete = self
        _blufiClient.peripheralDelegate = self
        _blufiClient.blufiDelegate = self
        return _blufiClient
    }()
    
    
    func dealloc() {
        self.client.close()
        DMBluetoothManager.shared.stop()
    }
}

extension DMAddDeviceController: CBCentralManagerDelegate, CBPeripheralDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        
    }
    ///连接设备成功
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
    }
    
    ///连接设备失败
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        connected = false
    }

    ///断开连接
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        connected = false
    }
}


extension DMAddDeviceController: BlufiDelegate {
    func blufi(_ client: BlufiClient, gattPrepared status: BlufiStatusCode, service: CBService?, writeChar: CBCharacteristic?, notifyChar: CBCharacteristic?) {
        print("DMAddDeviceController BlufiDelegate = \(status)")
        if status == StatusSuccess {
            self.connected = true
        } else if status == StatusSuccess {
            IDToast.id_show(msg: "main_search_bluetooth_fail".localized)
        }
    }
    func blufi(_ client: BlufiClient, didPostConfigureParams status: BlufiStatusCode) {
        print("DMAddDeviceController didPostConfigureParams = \(status)")
    }
    func blufi(_ client: BlufiClient, didReceiveCustomData data: Data, status: BlufiStatusCode) {
        self.bindingView.bindingBtn.isEnabled = true
        IDLoading.id_dismissWait()
        debugPrint("BlufiClient \(status)")
        if status != StatusSuccess {
            let popView = DMSearchFailToast()
            popView.titleLabel.text = "main_device_binding_fail".localized
            popView.subtitleLabel.text = "main_device_binding_fail_subtitle".localized
            popView.bottomBtn.setTitle("comm_no".localized, for: .normal)
            popView.bindingDevice = { [weak popView] in
                popView?.dismiss()
                //self?.bindingDevice()
            }
            popView.show()
            return
        }
        guard let str = String(data: data, encoding: .utf8) else {
            return
        }
        let strInt = Int(str) ?? 0
        if strInt == 500 {
            let popView = DMSearchFailToast()
            popView.titleLabel.text = "main_device_binding_fail".localized
            popView.subtitleLabel.text = "main_device_binding_fail_subtitle".localized
            popView.bottomBtn.setTitle("comm_no".localized, for: .normal)
            popView.bindingDevice = { [weak popView] in
                popView?.dismiss()
                //self?.bindingDevice()
            }
            popView.show()
            return
        }
        debugPrint("BlufiClient str \(str)")
        self.configureParams = true
        self.imsi = str
        gotoServicePostAddDevice()
        print("DMAddDeviceController didReceiveCustomData = \(str) \(status)")
    }
    
    func blufi(_ client: BlufiClient, didReceiveError errCode: Int) {
        print("DMAddDeviceController didReceiveError = \(errCode)")
    }
    func blufi(_ client: BlufiClient, didNegotiateSecurity status: BlufiStatusCode) {
        print("DMAddDeviceController didNegotiateSecurity = \(status)")
    }
    func blufi(_ client: BlufiClient, didReceiveDeviceStatusResponse response: BlufiStatusResponse?, status: BlufiStatusCode) {
        //print("DMAddDeviceController didReceiveDeviceStatusResponse = \(status) response \(response)")
    }
    func blufi(_ client: BlufiClient, didPostCustomData data: Data, status: BlufiStatusCode) {
        //print("DMAddDeviceController didPostCustomData = \(status)")
    }
    func blufi(_ client: BlufiClient, didReceiveDeviceVersionResponse response: BlufiVersionResponse?, status: BlufiStatusCode) {
        print("DMAddDeviceController didReceiveDeviceVersionResponse = \(status)")
    }
    func blufi(_ client: BlufiClient, didReceiveDeviceScanResponse scanResults: [BlufiScanResponse]?, status: BlufiStatusCode) {
        print("DMAddDeviceController didReceiveDeviceScanResponse = \(status)")
    }
//    func blufi(_ client: BlufiClient, gattNotification data: Data, packageType pkgType: PackageType, subType: SubType) -> Bool {
//
//    }
}

extension DMAddDeviceController {
    @objc func searchDeviceBtnAction() {
        /// 1.蓝牙
        TenBluetoothAuthManager.requestAuthStateAction {
            IDToast.id_show(msg: "main_search_open_bluetooth_tip".localized)
        } deniedAction: {
            IDToast.id_show(msg: "main_search_open_bluetooth_tip".localized)
        } unsupportedAction: {
            IDToast.id_show(msg: "main_search_open_bluetooth_tip".localized)
        } offAction: {
            IDToast.id_show(msg: "main_search_open_bluetooth_tip".localized)
        } onAction: {
            // 切换到 main 线程，处理
            DispatchQueue.global().async {
                let result = CLLocationManager.locationServicesEnabled()
                DispatchQueue.main.async {
                    if result && DMLocationManager.shared.hasLocationPermission() {
                        self.startScan()
                    } else {
                        IDToast.id_show(msg: "main_search_no_address_tip".localized)
                    }
                }
            }
        }
    }

    
    func startScan() {
        IDLoading.id_showWithWait(title: "main_search_searching".localized)
        DMBluetoothManager.shared.startScan { state in
            IDLoading.id_dismissWait()
            if state == .poweredOff {
                IDToast.id_show(msg: "main_search_open_bluetooth_tip".localized)
            } else if state == .searchFail {
                let popView = DMSearchFailToast()
                popView.bindingDevice = { [weak self] in
                    self?.searchDeviceBtnAction()
                }
                popView.show()
            } else if state == .searchSuccess {
                /// 0.开始显示绑定设备页面
                /// 1.蓝牙配网
                guard let uuid = DMBluetoothManager.shared.device?.identifier.uuidString else {
                    return
                }
                self.client.connect(uuid)
                DMBluetoothManager.shared.stop()
                self.bindingView.isHidden = false
            }
        }
    }
    
    func bindingDevice() {
        if self.configureParams == true {
            gotoServicePostAddDevice()
            return
        }
        if (isBlank(str: bindingView.nameField.text)) {
            IDToast.id_show(msg: "main_binding_device_name_place".localized)
            return
        }
        if (isBlank(str: bindingView.wifiNameField.text)) {
            IDToast.id_show(msg: "main_binding_device_wifi_toast".localized)
            return
        }
        if (isBlank(str: bindingView.wifipassField.text)) {
            IDToast.id_show(msg: "main_binding_device_wifi_pass_toast".localized)
            return
        }
        if self.connected == false {
            IDToast.id_show(msg: "main_device_connecting".localized)
            return
        }
        IDLoading.id_showWithWait(title: "main_device_bingding".localized)

        bindingView.bindingBtn.isEnabled = false
        // 进行蓝牙配网
        let params = BlufiConfigureParams()
        params.opMode = OpModeSta
        params.staSsid = bindingView.wifiNameField.text!
        params.staPassword = bindingView.wifipassField.text!

        client.configure(params)
        
        // https://www.jianshu.com/p/22b0e16c4cfb
        if let data = getLanguageCode().data(using: .utf8) {
            client.postCustomData(data)
        }
    }
    
    /// 2.成功之后调用接口
    func gotoServicePostAddDevice() {
        guard let lat = latitude else {
            bindingView.bindingBtn.isEnabled = true
            IDToast.id_show(msg: "main_search_no_address_tip".localized)
            return
        }
        guard let lng = longitude else {
            bindingView.bindingBtn.isEnabled = true
            IDToast.id_show(msg: "main_search_no_address_tip".localized)
            return
        }
        guard let imsi = self.imsi else {
            bindingView.bindingBtn.isEnabled = true
            IDToast.id_show(msg: "main_device_bingding_noimsi".localized)
            return
        }
        bindingView.bindingBtn.isEnabled = false
        let params = [
            "imsi": imsi,
            "name": bindingView.nameField.text!,
            "wifiName": bindingView.wifiNameField.text!,
            "wifiPassword": bindingView.wifipassField.text!,
            "lng": "\(lng)",
            "lat": "\(lat)"
        ]
        DMNetManager.shared.post(postAddDevice, params: params) { data in
            if let model = DMBaseModel.deserialize(from: data) {
                if model.msg != nil {
                    IDToast.id_show(msg: (model.msg)!)
                }
                if model.success == true {
                    NotificationCenter.default.post(name: Notification.Name(kDeviceInfoUpdateNeedRequest), object: nil,userInfo: nil)
                    self.navigationController?.popToRootViewController(animated: true)
                }
            }
            self.bindingView.bindingBtn.isEnabled = true
        } failure: { error in
            // 翻译 反了
            IDToast.id_show(msg: "main_device_bingding_success".localized)
            self.bindingView.bindingBtn.isEnabled = true
        }
    }
}

extension DMAddDeviceController: CLLocationManagerDelegate {
    func getLatitudeAndLongitude() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        
        switch CLLocationManager.authorizationStatus() {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .restricted:
            DMPermission.showAddressAlert()
        case .denied:
            DMPermission.showAddressAlert()
        case .authorizedAlways:
            locationManager.requestLocation()
        case .authorizedWhenInUse:
            locationManager.startUpdatingLocation()
        default:
            break
        }
        
        bindingView.wifiNameField.text = DMPermission.getWiFiName()
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        bindingView.wifiNameField.text = DMPermission.getWiFiName()

        latitude = location.coordinate.latitude
        longitude = location.coordinate.longitude
        
        print("Latitude: \(latitude), Longitude: \(longitude)")
        
        manager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Failed to get location: \(error.localizedDescription)")
    }
}


extension DMAddDeviceController {
    func addSearchView() {
        searchView.backgroundColor = UIColor.dm_blendedColor(colors1: DMB4C8D6, colors2: .white, size: kScreenBounds.size)
        view.addSubview(searchView)
        searchView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(kNaviHeight - 1)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        let tmpView = UIView()
        
        let att1 = getCon1AttributedString()
        let att2 = getCon2AttributedString()
        let att3 = getCon3AttributedString()
        
        conLab1.attributedText = att1
        conLab2.attributedText = att2
        conLab3.attributedText = att3
        
        conLab1.numberOfLines = 0
        conLab2.numberOfLines = 0
        conLab3.numberOfLines = 0
        
        conImg1.contentMode = .scaleAspectFit
        conImg2.contentMode = .scaleAspectFit
        conImg3.contentMode = .scaleAspectFit
        
        searchView.addSubview(conLab1)
        searchView.addSubview(conImg1)
        
        searchView.addSubview(conLab2)
        searchView.addSubview(conImg2)
        
        searchView.addSubview(conLab3)
        searchView.addSubview(conImg3)
        searchView.addSubview(tmpView)
        searchView.addSubview(searchBtn)

        conLab1.snp.makeConstraints { (maker) in
            maker.top.equalTo(view.snp.top).offset(kNaviHeight + 10)
            maker.leading.equalToSuperview().offset(24)
            maker.trailing.equalToSuperview().offset(-24)
            maker.height.equalTo(configSize(content: att1))
        }
        conImg1.snp.makeConstraints { (maker) in
            maker.top.equalTo(conLab1.snp.bottom).offset(10)
            maker.leading.equalToSuperview().offset(24)
            maker.trailing.equalToSuperview().offset(-24)
            maker.height.equalTo(100)
        }
        
        conLab2.snp.makeConstraints { (maker) in
            maker.top.equalTo(conImg1.snp.bottom).offset(10)
            maker.leading.equalToSuperview().offset(24)
            maker.trailing.equalToSuperview().offset(-24)
            maker.height.equalTo(configSize(content: att2))
        }
        conImg2.snp.makeConstraints { (maker) in
            maker.top.equalTo(conLab2.snp.bottom).offset(10)
            maker.leading.equalToSuperview().offset(24)
            maker.trailing.equalToSuperview().offset(-24)
            maker.height.equalTo(100)
        }
        
        conLab3.snp.makeConstraints { (maker) in
            maker.top.equalTo(conImg2.snp.bottom).offset(10)
            maker.leading.equalToSuperview().offset(24)
            maker.trailing.equalToSuperview().offset(-24)
            maker.height.equalTo(configSize(content: att3))
        }
        conImg3.snp.makeConstraints { (maker) in
            maker.top.equalTo(conLab3.snp.bottom).offset(10)
            maker.leading.equalToSuperview().offset(24)
            maker.trailing.equalToSuperview().offset(-24)
            maker.height.equalTo(100)
        }
        tmpView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.top.equalTo(conImg3.snp.bottom)
        }
        searchBtn.snp.makeConstraints { (maker) in
            maker.center.equalTo(tmpView)
            maker.width.equalTo(112)
            maker.height.equalTo(40)
        }

        ///< 设备改动。不显示此图片
        conImg3.isHidden = true
    }
    
    func getCon1AttributedString() -> NSMutableAttributedString {
        
        let contentAtt = NSMutableAttributedString()
        
        let con1 = NSMutableAttributedString(string: "main_binding_condition1_1".localized)
        con1.yy_font = .systemFont(ofSize: 16)
        con1.yy_color = DM2F2F2F
        contentAtt.append(con1)
        
        let con2 = NSMutableAttributedString(string: "main_binding_condition1_2".localized)
        con2.yy_font = .systemFont(ofSize: 16)
        con2.yy_color = DM5390BC
        contentAtt.append(con2)
        
        let con3 = NSMutableAttributedString(string: "main_binding_condition1_3".localized)
        con3.yy_font = .systemFont(ofSize: 16)
        con3.yy_color = DM2F2F2F
        contentAtt.append(con3)
        
        let con4 = NSMutableAttributedString(string: "main_binding_condition1_4".localized)
        con4.yy_font = .systemFont(ofSize: 16)
        con4.yy_color = DM5390BC
        contentAtt.append(con4)
        
        return contentAtt
    }
    
    func getCon2AttributedString() -> NSMutableAttributedString {
        let contentAtt = NSMutableAttributedString()
        
        let con1 = NSMutableAttributedString(string: "main_binding_condition2_1".localized)
        con1.yy_font = .systemFont(ofSize: 16)
        con1.yy_color = DM2F2F2F
        contentAtt.append(con1)
        
        let con2 = NSMutableAttributedString(string: "main_binding_condition2_2".localized)
        con2.yy_font = .systemFont(ofSize: 16)
        con2.yy_color = DM5390BC
        contentAtt.append(con2)
        
        let comIcon = UIImageView(frame: CGRect(x: 0, y: 0, width: 42, height: 42))
        comIcon.image = UIImage(named: "add_device_con")
        comIcon.contentMode = .center
        let imageViewAtt = NSMutableAttributedString.yy_attachmentString(withContent: comIcon, contentMode: .left, attachmentSize: CGSize(width: 44, height: 42), alignTo: UIFont.systemFont(ofSize: 12), alignment: .center)
        contentAtt.append(imageViewAtt)
        
        let con4 = NSMutableAttributedString(string: "main_binding_condition2_3".localized)
        con4.yy_font = .systemFont(ofSize: 16)
        con4.yy_color = DM2F2F2F
        contentAtt.append(con4)
        
        return contentAtt
    }
    func getCon3AttributedString() -> NSMutableAttributedString {
        let contentAtt = NSMutableAttributedString()
        
        let con1 = NSMutableAttributedString(string: "main_binding_condition3_1".localized)
        con1.yy_font = .systemFont(ofSize: 16)
        con1.yy_color = DM2F2F2F
        contentAtt.append(con1)
        
        let con2 = NSMutableAttributedString(string: "main_binding_condition3_2".localized)
        con2.yy_font = .systemFont(ofSize: 16)
        con2.yy_color = DM5390BC
        contentAtt.append(con2)
        
        let con4 = NSMutableAttributedString(string: "main_binding_condition3_3".localized)
        con4.yy_font = .systemFont(ofSize: 16)
        con4.yy_color = DM2F2F2F
        contentAtt.append(con4)
        
        return contentAtt
    }
    
    func configSize(content: NSMutableAttributedString) -> CGFloat {
        let textLayout = YYTextLayout(containerSize: CGSize(width: kScreenWidth - (24 * 2), height: .greatestFiniteMagnitude), text: content)
        let textSize = textLayout?.textBoundingSize
        
        
        if let size = textSize {
            if size.height <= 44 {
                return 44
            } else {
                return ceil(size.height)
            }
        }
        return 44
    }
    
}
