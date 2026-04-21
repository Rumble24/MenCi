//
//  DMBindingDeviceView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/7.
//

/*
 "main_binding_device_name" = "设备名称";
 "main_binding_device_wifi_name" = "WiFi名称";
 "main_binding_device_wifi_name_sub" = "（请选择2.4GWIFI)";
 "main_binding_device_wifi_pass" = "WIFI密码";
 */
import UIKit

class DMBindingDeviceView: UIView {
    
    var bindingDevice: (() -> ())?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        titleLabel.text = DMBluetoothManager.shared.CperipheralName
        wifiNameLabel.attributedText = getWifiNameAttString()
        
        addSubview(image)
        addSubview(titleLabel)
        addSubview(successLabel)
        addSubview(lineView)
        
        addSubview(nameLabel)
        addSubview(nameField)
        
        addSubview(wifiNameLabel)
        addSubview(wifiNameField)
        
        addSubview(wifipassLabel)
        addSubview(wifipassField)
        
        addSubview(bindingBtn)
        
        image.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(32)
            make.top.equalToSuperview().offset(22)
            make.width.equalTo(36)
            make.height.equalTo(54)
        }
        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(94)
            make.top.equalToSuperview().offset(22)
        }
        successLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(94)
            make.top.equalTo(titleLabel.snp.bottom).offset(4)
        }
        lineView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(94)
            make.bottom.equalTo(image)
            make.height.equalTo(1)
            make.trailing.equalToSuperview().offset(-80)
        }
        
        nameLabel.snp.makeConstraints { make in
            make.top.equalTo(image.snp.bottom).offset(56)
            make.leading.equalToSuperview().offset(22)
        }
        nameField.snp.makeConstraints { make in
            make.top.equalTo(nameLabel.snp.bottom).offset(15)
            make.leading.equalToSuperview().offset(15)
            make.trailing.equalToSuperview().offset(-15)
            make.height.equalTo(46)
        }
        
        wifiNameLabel.snp.makeConstraints { make in
            make.top.equalTo(nameField.snp.bottom).offset(15)
            make.leading.equalToSuperview().offset(22)
        }
        wifiNameField.snp.makeConstraints { make in
            make.top.equalTo(wifiNameLabel.snp.bottom).offset(15)
            make.leading.equalToSuperview().offset(15)
            make.trailing.equalToSuperview().offset(-15)
            make.height.equalTo(46)
        }
        
        wifipassLabel.snp.makeConstraints { make in
            make.top.equalTo(wifiNameField.snp.bottom).offset(15)
            make.leading.equalToSuperview().offset(22)
        }
        wifipassField.snp.makeConstraints { make in
            make.top.equalTo(wifipassLabel.snp.bottom).offset(15)
            make.leading.equalToSuperview().offset(15)
            make.trailing.equalToSuperview().offset(-15)
            make.height.equalTo(46)
        }
        
        bindingBtn.snp.makeConstraints { (maker) in
            maker.bottom.equalToSuperview().offset(-128)
            maker.centerX.equalToSuperview()
            maker.width.equalTo(112)
            maker.height.equalTo(40)
        }
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    let attrs = [
        NSAttributedString.Key.font: UIFont.systemFont(ofSize:16),
        NSAttributedString.Key.foregroundColor: DMD1D1D1
    ]
    
    var image = UIImageView(loacalImageStr: "binding_device_image")
    var titleLabel = UILabel(font: .systemFont(ofSize: 18), textColor: .white, textAlignment: .left)
    var successLabel = UILabel(text: "main_search_device_success".localized, font: .italicBoldFont(ofSize: 18), textColor: DM5390BC, textAlignment: .left)
    var lineView = UIView(bgColor: .white)
    
    var nameLabel = UILabel(text: "main_binding_device_name".localized, font: .boldSystemFont(ofSize: 18), textColor: DM5390BC, textAlignment: .left)
    lazy var nameField : DMTextField = {
        let textField = DMTextField()
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"main_binding_device_name_place".localized, attributes: attrs)
        textField.clearButtonMode = .whileEditing
        textField.leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 15, height: 1))
        textField.leftViewMode = .always
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    
    var wifiNameLabel = UILabel(font: .boldSystemFont(ofSize: 18), textColor: DM5390BC, textAlignment: .left)
    lazy var wifiNameField : DMTextField = {
        let textField = DMTextField()
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"main_binding_device_wifi_toast".localized, attributes: attrs)
        textField.clearButtonMode = .whileEditing
        textField.leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 15, height: 1))
        textField.leftViewMode = .always
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    
    var wifipassLabel = UILabel(text: "main_binding_device_wifi_pass".localized, font: .boldSystemFont(ofSize: 18), textColor: DM5390BC, textAlignment: .left)
    lazy var wifipassField : DMTextField = {
        let textField = DMTextField()
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"main_binding_device_wifi_pass_place".localized, attributes: attrs)
        textField.clearButtonMode = .whileEditing
        textField.leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 15, height: 1))
        textField.leftViewMode = .always
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    
    var bindingBtn = UIButton(
        title: "main_binding_device".localized,
        titleColor: .white,
        font: UIFont.mediumFont(ofSize: 13),
        bgColor: DM5390BC,
        cornerRadius: 5,
        target: self, action: #selector(bindingBtnAction)
    )
    
    func getWifiNameAttString() -> NSMutableAttributedString {
        
        let contentAtt = NSMutableAttributedString()
        
        let con1 = NSMutableAttributedString(string: "main_binding_device_wifi_name".localized)
        con1.yy_font = .boldSystemFont(ofSize: 18)
        con1.yy_color = DM5390BC
        contentAtt.append(con1)
        
        let con2 = NSMutableAttributedString(string: "main_binding_device_wifi_name_sub".localized)
        con2.yy_font = .systemFont(ofSize: 12)
        con2.yy_color = UIColor(hexString: "#262626")
        contentAtt.append(con2)
        
        return contentAtt
    }
}

extension DMBindingDeviceView :UITextFieldDelegate {
    @objc func bindingBtnAction() {
        self.bindingDevice?()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        nameField.resignFirstResponder()
        wifiNameField.resignFirstResponder()
        return true
    }
}
