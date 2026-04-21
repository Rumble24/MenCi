//
//  DMRegisterController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/1.
//

import UIKit
import YYText
import Alamofire

class DMRegisterController: DMBaseController {

    private var count: Int?
    private var timer: Timer?
    var codeUUid: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let bg = UIView()
        bg.backgroundColor = UIColor.dm_blendedColor(colors1: DMB4C8D6, colors2: .white, size: kScreenBounds.size)
        view.addSubview(bg)
        bg.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        view.addSubview(closeBtn)
        view.addSubview(titleLabel)

        view.addSubview(phoneField)
        view.addSubview(passwordField)
        view.addSubview(passwordAgainField)
        view.addSubview(codeField)
        view.addSubview(getCodeLabel)

        view.addSubview(loginBtn)

//        view.addSubview(appleLoginBtn)
//        view.addSubview(ggLoginBtn)
//        view.addSubview(fbLoginBtn)
        
        view.addSubview(bottomLabel)
        
        let titleLabelTop = kAdaptNaviHeight > 20 ? 54 : 34
        let phoneFieldTop = kAdaptNaviHeight > 20 ? 70 : 40
        
        closeBtn.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(kAdaptNaviHeight)
            make.leading.equalToSuperview().offset(6)
            make.height.width.equalTo(44)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(closeBtn.snp.bottom).offset(titleLabelTop)
            make.centerX.equalToSuperview()
            make.height.equalTo(36)
        }
        
        phoneField.snp.makeConstraints { (make) in
            make.top.equalTo(titleLabel.snp.bottom).offset(phoneFieldTop)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(52)
        }
        passwordField.snp.makeConstraints { (make) in
            make.top.equalTo(phoneField.snp.bottom).offset(18)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(52)
        }
        passwordAgainField.snp.makeConstraints { (make) in
            make.top.equalTo(passwordField.snp.bottom).offset(18)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(52)
        }
        codeField.snp.makeConstraints { (make) in
            make.top.equalTo(passwordAgainField.snp.bottom).offset(18)
            make.leading.equalToSuperview().offset(20)
            make.width.equalTo(kScreenWidth - 155 - 20)
            make.height.equalTo(52)
        }
        getCodeLabel.snp.makeConstraints { (make) in
            make.top.equalTo(passwordAgainField.snp.bottom).offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.width.equalTo(120)
            make.height.equalTo(48)
        }
        
        loginBtn.snp.makeConstraints { (make) in
            make.top.equalTo(codeField.snp.bottom).offset(38)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(48)
        }
        
//        appleLoginBtn.snp.makeConstraints { make in
//            make.bottom.equalTo(bottomLabel.snp.top).offset(-22)
//            make.leading.equalToSuperview().offset((kScreenWidth - 150 - 72 * kWRadio) / 2.0)
//            make.height.equalTo(50)
//        }
//        ggLoginBtn.snp.makeConstraints { make in
//            make.bottom.equalTo(bottomLabel.snp.top).offset(-22)
//            make.leading.equalTo(appleLoginBtn.snp.trailing).offset(36 * kWRadio)
//            make.width.height.equalTo(50)
//        }
//        fbLoginBtn.snp.makeConstraints { make in
//            make.bottom.equalTo(bottomLabel.snp.top).offset(-22)
//            make.leading.equalTo(ggLoginBtn.snp.trailing).offset(36 * kWRadio)
//            make.width.height.equalTo(50)
//        }
        
        bottomLabel.snp.makeConstraints { make in
            make.height.equalTo(40)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().offset(-kAdaptTabHeight)
            make.width.lessThanOrEqualTo(kScreenWidth - 40)
        }
        
        phoneNumBecomeFirstResponder()
    }
    
    let attrs = [
        NSAttributedString.Key.font: UIFont.systemFont(ofSize:16),
        NSAttributedString.Key.foregroundColor: DMD1D1D1]
    
    private lazy var closeBtn : UIButton = {
        let btn = UIButton(type: .custom)
        btn.setImage(UIImage.flipped(name: "common_back")?.withRenderingMode(.alwaysOriginal), for: .normal)
        btn.addTarget(self, action: #selector(closeBtnAction), for: .touchUpInside)
        return btn
    }()
    private var titleLabel = UILabel(text: "register_title".localized, font: .systemFont(ofSize: 32, weight: .medium), textColor: DM4787B5)

    private lazy var phoneField : UITextField = {
        let textField = UITextField()
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"register_phone_or_email".localized, attributes: attrs)
        
        textField.clearButtonMode = .whileEditing
        let leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 12 + 20 + 20, height: 52))
        let img = UIImageView(loacalImageStr: "register_phone")
        img.frame = CGRect(x: 12, y: 15, width: 16, height: 22)
        leftView.addSubview(img)
        textField.leftView = leftView
        textField.leftViewMode = .always
        
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    
    private lazy var passwordField : UITextField = {
        let textField = UITextField()
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"login_password_placeholder".localized, attributes: attrs)
        
        textField.clearButtonMode = .whileEditing

        let leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 12 + 20 + 20, height: 52))
        let img = UIImageView(loacalImageStr: "register_password")
        img.frame = CGRect(x: 12, y: 16, width: 18, height: 20)
        leftView.addSubview(img)
        textField.leftView = leftView
        textField.leftViewMode = .always
        
        textField.isSecureTextEntry = true
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    private lazy var passwordAgainField : UITextField = {
        let textField = UITextField()
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"register_password_ensure".localized, attributes: attrs)
        
        textField.clearButtonMode = .whileEditing

        let leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 12 + 20 + 20, height: 52))
        let img = UIImageView(loacalImageStr: "register_password")
        img.frame = CGRect(x: 12, y: 16, width: 18, height: 20)
        leftView.addSubview(img)
        textField.leftView = leftView
        textField.leftViewMode = .always
        
        textField.isSecureTextEntry = true
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()

    /// codeField
    private lazy var codeField : UITextField = {
        let textField = UITextField()
        textField.keyboardType = .numberPad
        if #available(iOS 12.0, *) {
            textField.textContentType = .oneTimeCode
        }
        textField.delegate = self
        textField.textColor = .black
        textField.attributedPlaceholder = NSAttributedString.init(string:"login_mobile_code".localized, attributes: attrs)
        
        textField.clearButtonMode = .whileEditing

        let leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 12 + 20 + 20, height: 52))
        let img = UIImageView(loacalImageStr: "register_code")
        img.frame = CGRect(x: 12, y: 16, width: 18, height: 20)
        leftView.addSubview(img)
        textField.leftView = leftView
        textField.leftViewMode = .always
        
        textField.backgroundColor = UIColor(hexString: "#F3F8FB")
        textField.layer.cornerRadius = 4
        return textField
    }()
    
    /// getCodeLabel
    private lazy var getCodeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "login_get_code".localized
        label.textAlignment = NSTextAlignment.center
        label.layer.cornerRadius = 24
        label.backgroundColor = DM5390BC
        label.layer.masksToBounds = true

        label.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer.init(target: self, action: #selector(getCodeBtnAction))
        label.addGestureRecognizer(tap)
        return label
    }()
    
    private lazy var loginBtn: UIButton = {
        let btn = UIButton(title: "register_title".localized, titleColor: .white, font: UIFont.systemFont(ofSize: 15, weight: .medium), bgColor: DM5390BC, cornerRadius: 24)
        btn.addTarget(self, action: #selector(registerBtnAction), for: .touchUpInside)
        return btn
    }()
    
//    /// Apple loginBtn
//    private lazy var appleLoginBtn : UIButton = {
//        let btn = UIButton(imageStr: "login_Apple")
//        btn.addTarget(self, action: #selector(appleLoginBtnAction), for: .touchUpInside)
//        return btn
//    }()
//    /// Apple loginBtn
//    private lazy var fbLoginBtn : UIButton = {
//        let btn = UIButton(imageStr: "login_Facebook")
//        btn.addTarget(self, action: #selector(facebookLoginBtnAction), for: .touchUpInside)
//        return btn
//    }()
//    /// Apple loginBtn
//    private lazy var ggLoginBtn : UIButton = {
//        let btn = UIButton(imageStr: "login_Google")
//        btn.addTarget(self, action: #selector(googleLoginBtnAction), for: .touchUpInside)
//        return btn
//    }()
    
    private lazy var policyBtn : UIButton = {
        let btn = UIButton(type: .custom)
        btn.frame = CGRect(x: 0, y: 0, width: 18, height: 18)
        btn.adjustsImageWhenHighlighted = false
        btn.setImage(UIImage(named: "login_policy_normal"), for: .normal)
        btn.setImage(UIImage(named: "login_policy_selected"), for: .selected)
        btn.addTarget(self, action: #selector(policyBtnActionAction), for: .touchUpInside)
        return btn
    }()
    private lazy var bottomLabel: YYLabel = {
        let string1: String = "login_read_and_agree".localized
        let string2: String = "login_privacy_policy".localized
        let string3: String = "login_and".localized
        let string4: String = "login_user_agreement".localized
        let wholeString: String = string1 + string2 + string3 + string4
        
        let content = NSMutableAttributedString(string: wholeString)
           
        content.yy_font = .systemFont(ofSize: 12)
        content.yy_color = UIColor(hexString: "#737880")
        
        let range2 = NSString(string: wholeString).range(of: string2)
        content.yy_setTextHighlight(range2, color: DM5390BC, backgroundColor: nil, tapAction: { [weak self] (containerView, text, range, rect) in
            self?.openFile(url: getPrivacyPolicy)
        })
        
        let range4 = NSString(string: wholeString).range(of: string4)
        content.yy_setTextHighlight(range4, color: DM5390BC, backgroundColor: nil, tapAction: { [weak self] (containerView, text, range, rect) in
            self?.openFile(url: getUserAgreement)
        })

        let contentAtt = NSMutableAttributedString()

        let imageViewAtt = NSMutableAttributedString.yy_attachmentString(withContent: policyBtn, contentMode: .left, attachmentSize: CGSize(width: 18, height: 18), alignTo: UIFont.systemFont(ofSize: 12), alignment: .center)
        contentAtt.append(imageViewAtt)
        
        let viewAtt = NSMutableAttributedString.yy_attachmentString(withContent: UIView(), contentMode: .left, attachmentSize: CGSize(width: 6, height: 6), alignTo: UIFont.systemFont(ofSize: 12), alignment: .center)
        contentAtt.append(viewAtt)
        
        contentAtt.append(content)
        
        let label = YYLabel()
        label.attributedText = contentAtt
        label.numberOfLines = 2
        label.textAlignment = NSTextAlignment.center
        
        return label
    }()
}

extension DMRegisterController {
    @objc func closeBtnAction() {
        self.navigationController?.popViewController(animated: true)
    }
    @objc func registerBtnAction() {
        let phone = phoneField.text
        if (isBlank(str: phone)) {
            IDToast.id_show(msg: "login_mobile_num_toast".localized)
            return
        }
        if phone!.isPhoneNum == false && phone!.validateEmail() == false {
            IDToast.id_show(msg: "login_mobile_num_correct_toast".localized)
            return
        }
        
        if (isBlank(str: passwordField.text) || isBlank(str: passwordAgainField.text)) {
            IDToast.id_show(msg: "login_password_placeholder".localized)
            return
        }
        if (passwordField.text != passwordAgainField.text) {
            IDToast.id_show(msg: "register_password_toast".localized)
            return
        }
        if (isBlank(str: codeField.text)) {
            IDToast.id_show(msg: "login_mobile_code_toast".localized)
            return
        }
        
        // 限制一下密码长度5-20位
        if passwordField.text!.count < 5 || passwordField.text!.count > 20 {
            IDToast.id_show(msg: "register_password_count_toast".localized)
            return
        }
        
        if self.policyBtn.isSelected == false {
            IDToast.id_show(msg: "login_selected_agreement_toast".localized)
            return
        }
        loginBtn.isEnabled = false
        IDLoading.id_show(onView: self.view)
        let params = [
            "username": phoneField.text!,
            "mobile": phoneField.text!,
            "password": passwordField.text!,
            "confirmPassword": passwordAgainField.text!,
            "smsCode": codeField.text!,
            "uuid": codeUUid ?? ""
        ]
        DMNetManager.shared.post(postRegister, params: params) { data in
            if let model = DMBaseModel.deserialize(from: data) {
                if model.success == true {
                    self.closeBtnAction()
                } else {
                    if model.msg != nil {
                        IDToast.id_show(msg: (model.msg)!)
                    }
                }
            }
            IDLoading.id_dismiss()
            self.loginBtn.isEnabled = true
        } failure: { error in
            IDToast.id_show(msg: "comm_failure".localized)
            IDLoading.id_dismiss()
            self.loginBtn.isEnabled = false
        }
    }
    @objc func appleLoginBtnAction() {
        //self.phoneLoginClick?()
    }
    @objc func facebookLoginBtnAction() {
        //self.phoneLoginClick?()
    }
    @objc func googleLoginBtnAction() {
        //self.phoneLoginClick?()
    }
    @objc func policyBtnActionAction() {
        policyBtn.isSelected = !policyBtn.isSelected
    }
}



// 获取验证码
extension DMRegisterController :UITextFieldDelegate {
    @objc func getCodeBtnAction() {
        if (phoneField.text == nil || phoneField.text?.isEmpty == true) {
            IDToast.id_show(msg: "login_mobile_num_toast".localized)
            return
        }
        IDLoading.id_show(onView: self.view)
        
        let phoneNum = phoneField.text
        DMNetManager.shared.post(postCode, params: ["mobile": phoneNum!]) { data in
            if let model = DMCodeModel.deserialize(from: data) {
                if model.success == true {
                    self.codeUUid = model.uuid
                    self.countDown(timeout: 60)
                    self.codeField.becomeFirstResponder()
                } else {
                    if model.msg != nil {
                        IDToast.id_show(msg: (model.msg)!)
                    }
                }
            }
            IDLoading.id_dismiss()
        } failure: { error in
            IDToast.id_show(msg: "comm_failure".localized)
            IDLoading.id_dismiss()
        }
    }
    func countDown(timeout: Int) {
        self.count = timeout
        self.getCodeLabel.isUserInteractionEnabled = false

        if self.timer != nil {
            self.timer?.invalidate()
            self.timer = nil
        }
        weak var weakSelf = self
        self.timer = Timer.init(timeInterval: 1, repeats: true) { (time) in
            weakSelf?.timerFired()
        }
        RunLoop.current.add(self.timer!, forMode: .common)
        self.timer!.fire()
    }
    
    func timerFired() {
        if self.count != 1 {
            self.count! -= 1
            let string = String(format: "%@(%ds)", "login_reget_code".localized, self.count ?? 0)
            self.getCodeLabel.text = string
        } else {
            self.timer?.invalidate()
            self.timer = nil
            self.getCodeLabel.isUserInteractionEnabled = true
            self.getCodeLabel.text = "login_get_code".localized
        }
    }
    func phoneNumBecomeFirstResponder() {
        passwordField.resignFirstResponder()
        passwordAgainField.resignFirstResponder()
        phoneField.resignFirstResponder()
        codeField.resignFirstResponder()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        passwordField.resignFirstResponder()
        passwordAgainField.resignFirstResponder()
        phoneField.resignFirstResponder()
        codeField.resignFirstResponder()
        return true
    }
}


extension DMRegisterController {
    func openFile(url: String) {
        DMNetManager.shared.get(url, params: nil) { data in
            if let model = DMAboutModel.deserialize(from: data) {
                if let content = model.data?.itemContent {
                    self.gotoWebView(content: content, title: model.data?.itemName)
                }
                else if let path = model.data?.path {
                    self.gotoDownloadFile(path: path)
                }
            }
        } failure: { error in
            
        }
    }
    
    func gotoWebView(content: String, title : String?) {
        let vc = DMWebViewController()
        vc.content = content
        vc.tit = title
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func gotoDownloadFile(path: String) {
        let urlStr = DMDomin + path
        guard let url = URL(string: urlStr) else {
            return
        }
        // 获取文件名
        let fileName = url.lastPathComponent
        guard let docString = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first else {
            return
        }
        let localPath = (docString as NSString).appendingPathComponent(fileName)
        if FileManager.default.fileExists(atPath: localPath) {
            let url = URL(fileURLWithPath: localPath)
            let _ = self.openDocumentFile(url: url)
        } else {
            let to = DownloadRequest.suggestedDownloadDestination()
            AF.download(urlStr, to: to)
                .response { response in
                    if let url = response.fileURL {
                        let _ = self.openDocumentFile(url: url)
                    }
                }
        }
    }
}

extension DMRegisterController: UIDocumentInteractionControllerDelegate {
    func openDocumentFile(url: URL) -> Bool {
        UIBarButtonItem.appearance().tintColor = DM5390BC

        let documentController = UIDocumentInteractionController(url: url)
        documentController.delegate = self
        if !documentController.presentPreview(animated: true) {
            return false
        }
        return true
    }
    
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return self
    }
    
    func documentInteractionControllerRectForPreview(_ controller: UIDocumentInteractionController) -> CGRect {
        return self.view.frame
    }

    func documentInteractionControllerViewForPreview(_ controller: UIDocumentInteractionController) -> UIView? {
        return self.view
    }
}
