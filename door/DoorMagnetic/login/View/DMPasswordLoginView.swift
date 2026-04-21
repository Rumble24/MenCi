//
//  DMPasswordLoginView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/30.
//

import UIKit

class DMPasswordLoginView: UIView {

    //var codeUUid: String?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        addSubview(accountField)
        addSubview(passwordField)
        
        addSubview(passwordHoldBtn)
        
//        addSubview(codeField)
//        addSubview(codeImage)

        addSubview(forgetBtn)
        
        passwordHoldBtn.setImage(UIImage(named: "password_selected_hold"), for: .selected)

        accountField.snp.makeConstraints { (make) in
            make.top.equalToSuperview().offset(8)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(52)
        }
        passwordField.snp.makeConstraints { (make) in
            make.top.equalTo(accountField.snp.bottom).offset(18)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(52)
        }
        passwordHoldBtn.snp.makeConstraints { (make) in
            make.centerY.equalTo(passwordField)
            make.trailing.equalToSuperview().offset(-12-20)
            make.width.height.equalTo(34)
        }
        
//        codeField.snp.makeConstraints { (make) in
//            make.top.equalTo(passwordField.snp.bottom).offset(18)
//            make.leading.equalToSuperview().offset(20)
//            make.trailing.equalToSuperview().offset(-146)
//            make.height.equalTo(52)
//        }
//        codeImage.snp.makeConstraints { (make) in
//            make.top.equalTo(passwordField.snp.bottom).offset(18)
//            make.trailing.equalToSuperview().offset(-20)
//            make.width.equalTo(112)
//            make.height.equalTo(52)
//        }
        
        forgetBtn.snp.makeConstraints { (make) in
            make.top.equalTo(passwordField.snp.bottom)
            make.leading.equalToSuperview().offset(24)
            make.height.equalTo(8+22+8)
        }
        
        

        //getCaptchaImage()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    let attrs = [
        NSAttributedString.Key.font: UIFont.systemFont(ofSize:16),
        NSAttributedString.Key.foregroundColor: DMD1D1D1]
    
    lazy var accountField : UITextField = {
        let textField = UITextField()
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"register_phone_or_email".localized, attributes: attrs)
        textField.clearButtonMode = .whileEditing
        textField.leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 15, height: 1))
        textField.leftViewMode = .always
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    lazy var passwordField : UITextField = {
        let textField = UITextField()
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"login_password_placeholder".localized, attributes: attrs)
        textField.clearButtonMode = .never
        textField.isSecureTextEntry = true
        textField.leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 15, height: 1))
        textField.leftViewMode = .always
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    private lazy var passwordHoldBtn : UIButton = {
        let btn = UIButton(imageStr: "password_hold", target: self, action: #selector(passwordHoldBtnAction))
        return btn
    }()
    
//    lazy var codeField : UITextField = {
//        let textField = UITextField()
//        textField.keyboardType = .namePhonePad;
//        textField.delegate = self
//        textField.textColor = .black
//        textField.attributedPlaceholder = NSAttributedString.init(string:"login_mobile_code".localized, attributes: attrs)
//        textField.clearButtonMode = .whileEditing
//        textField.leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 15, height: 1))
//        textField.leftViewMode = .always
//        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
//        textField.layer.cornerRadius = 4
//        return textField
//    }()
//    private lazy var codeImage = UIImageView(bgColor: UIColor(hexString: "#F3F8FB"), cornerRadius: 4)
    private lazy var forgetBtn : UIButton = {
        let btn = UIButton(title: "login_forget_password".localized, titleColor: DM5390BC, font: .systemFont(ofSize: 16))
        btn.addTarget(self, action: #selector(forgetBtnAction), for: .touchUpInside)
        return btn
    }()
}


extension DMPasswordLoginView :UITextFieldDelegate {
//    func getCaptchaImage() {
//        DMNetManager.shared.get(getCodeImage, params: nil) { data in
//            if let model = DMCaptchaImageModel.deserialize(from: data) {
//                //
//                if model.success == true {
//                    self.codeUUid = model.uuid
//                    self.codeImage.image = model.captchaImage
//                } else {
//
//                }
//            }
//        } failure: { error in
//        }
//    }
    
    @objc func passwordHoldBtnAction() {
        passwordHoldBtn.isSelected = !passwordHoldBtn.isSelected
        passwordField.isSecureTextEntry = !passwordHoldBtn.isSelected
    }
    
    @objc func forgetBtnAction() {
        let vc = DMPasswordController()
        UIViewController.pushViewController(vc, animated: true)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        accountField.resignFirstResponder()
        passwordField.resignFirstResponder()
        //codeField.resignFirstResponder()
        return true
    }
}
