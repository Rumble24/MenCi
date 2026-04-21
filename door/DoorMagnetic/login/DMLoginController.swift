//
//  DMLoginController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/30.
//
/*
 上面一张图
 下面
 */
import UIKit
import JXSegmentedView
import YYText
import Alamofire

class DMLoginController: DMBaseController {

    private var titles = ["login_phone_title".localized, "login_password_title".localized]

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        
        setupData()
    }
    

    private lazy var topImage = UIImageView(loacalImageStr: "login_top")
    private var segmentedDataSource: JXSegmentedTitleDataSource = {
        let dataSource = JXSegmentedTitleDataSource()
        dataSource.isTitleColorGradientEnabled = true
        dataSource.titleSelectedColor = DM5390BC
        dataSource.titleNormalColor = DM737880
        
        dataSource.titleSelectedFont = UIFont.boldSystemFont(ofSize: 18)
        dataSource.titleNormalFont = UIFont.systemFont(ofSize: 16, weight: .medium)
        dataSource.itemSpacing = 30
        dataSource.isItemSpacingAverageEnabled = false
        dataSource.isTitleColorGradientEnabled = true
        dataSource.isTitleZoomEnabled = true
        dataSource.titleSelectedZoomScale = 1.125
        return dataSource
    }()
    private var segmentedView: JXSegmentedView = {
        let segmentedView = JXSegmentedView()
        return segmentedView
    }()
    private var phoneView = DMPhoneLoginView()
    private var passwordView = DMPasswordLoginView()
    
    
    private lazy var centerView = UIView()
    private lazy var loginBtn: UIButton = {
        let btn = UIButton(title: "login_login".localized, titleColor: .white, font: UIFont.systemFont(ofSize: 15, weight: .medium), bgColor: DM5390BC, cornerRadius: 24)
        btn.addTarget(self, action: #selector(loginBtnAction), for: .touchUpInside)
        return btn
    }()
    
    // 我已阅读并同意 《隐私政策》 及 《用户服务协议》
    private lazy var registerLabel: YYLabel = {
        let string1: String = ""
        let string2: String = "register_title".localized
        let wholeString: String = string1 + string2
        
        let content = NSMutableAttributedString(string: wholeString)

        content.yy_font = .systemFont(ofSize: 14)
        content.yy_color = UIColor(hexString: "#737880")
        
        let range2 = NSString(string: wholeString).range(of: string2)
        
        content.yy_setTextHighlight(range2, color: DM5390BC, backgroundColor: nil, tapAction: { [weak self] (containerView, text, range, rect) in
            self?.navigationController?.pushViewController(DMRegisterController(), animated: true)
        })

        let label = YYLabel()
        label.attributedText = content
        label.numberOfLines = 2
        label.textAlignment = NSTextAlignment.center
        
        return label
    }()
    
    
    /// Apple loginBtn
    private lazy var appleLoginBtn : UIButton = {
        let btn = UIButton(imageStr: "login_Apple")
        btn.addTarget(self, action: #selector(appleLoginBtnAction), for: .touchUpInside)
        return btn
    }()
    /// Apple loginBtn
//    private lazy var fbLoginBtn : UIButton = {
//        let btn = UIButton(imageStr: "login_Facebook")
//        btn.addTarget(self, action: #selector(facebookLoginBtnAction), for: .touchUpInside)
//        return btn
//    }()
    /// Apple loginBtn
    private lazy var ggLoginBtn : UIButton = {
        let btn = UIButton(imageStr: "login_Google")
        btn.addTarget(self, action: #selector(googleLoginBtnAction), for: .touchUpInside)
        return btn
    }()
    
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

extension DMLoginController: JXSegmentedViewDelegate {
    func setupUI() {
        
        passwordView.isHidden = true
        let segmentHeight = 44.0
        segmentedView.dataSource = segmentedDataSource
        segmentedView.delegate = self
        
        self.view.addSubview(topImage)
        self.view.addSubview(segmentedView)
        self.view.addSubview(phoneView)
        self.view.addSubview(passwordView)
        
        self.view.addSubview(centerView)
        centerView.addSubview(loginBtn)
        centerView.addSubview(registerLabel)

        self.view.addSubview(appleLoginBtn)
        self.view.addSubview(ggLoginBtn)
        //self.view.addSubview(fbLoginBtn)
        
        self.view.addSubview(bottomLabel)

        topImage.snp.makeConstraints { make in
            make.top.equalTo(view)
            make.leading.equalTo(view)
            make.trailing.equalTo(view)
            make.height.equalTo(435 * kWRadio)
        }
        segmentedView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset((kAdaptNaviHeight > 20 ? 258 : 246) * kWRadio)
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(segmentHeight)
        }
        phoneView.snp.makeConstraints { make in
            make.top.equalTo(segmentedView.snp.bottom)
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(150)
        }
        passwordView.snp.makeConstraints { make in
            make.top.equalTo(segmentedView.snp.bottom)
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(250)
        }
        
        centerView.snp.makeConstraints { make in
            make.top.equalTo(segmentedView.snp.bottom).offset(150 + 34)
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(48 + 16 + 24)
        }
        loginBtn.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.height.equalTo(48)
        }
        registerLabel.snp.makeConstraints { make in
            make.top.equalTo(loginBtn.snp.bottom).offset(16)
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(24)
        }
        if #available(iOS 13.0, *) {
            appleLoginBtn.snp.makeConstraints { make in
                make.bottom.equalTo(bottomLabel.snp.top).offset(-12)
                make.leading.equalToSuperview().offset((kScreenWidth - 100 - 36 * kWRadio) / 2.0)
                make.width.height.equalTo(50)
            }
            ggLoginBtn.snp.makeConstraints { make in
                make.bottom.equalTo(bottomLabel.snp.top).offset(-12)
                make.leading.equalTo(appleLoginBtn.snp.trailing).offset(36 * kWRadio)
                make.width.height.equalTo(50)
            }
//            fbLoginBtn.snp.makeConstraints { make in
//                make.bottom.equalTo(bottomLabel.snp.top).offset(-22)
//                make.leading.equalTo(ggLoginBtn.snp.trailing).offset(36 * kWRadio)
//                make.width.height.equalTo(50)
//            }
        } else {
            appleLoginBtn.isHidden = true
            ggLoginBtn.snp.makeConstraints { make in
                make.bottom.equalTo(bottomLabel.snp.top).offset(-12)
                make.centerX.equalToSuperview()
                make.width.height.equalTo(50)
            }
//            fbLoginBtn.snp.makeConstraints { make in
//                make.bottom.equalTo(bottomLabel.snp.top).offset(-22)
//                make.leading.equalTo(ggLoginBtn.snp.trailing).offset(36 * kWRadio)
//                make.width.height.equalTo(50)
//            }
        }


        bottomLabel.snp.makeConstraints { make in
            make.height.equalTo(40)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().offset(-kAdaptTabHeight - 10)
            make.width.lessThanOrEqualTo(kScreenWidth - 40)
        }
    }
    
    private func setupData() {
        self.segmentedDataSource.titles = titles

        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()) {
            self.segmentedView.reloadData()
        }
    }
    
    func segmentedView(_ segmentedView: JXSegmentedView, didSelectedItemAt index: Int) {
        if let dotDataSource = segmentedDataSource as? JXSegmentedDotDataSource {
            //先更新数据源的数据
            dotDataSource.dotStates[index] = false
            //再调用reloadItem(at: index)
            //segmentedView.reloadItem(at: index)
        }
        phoneView.isHidden = index == 1
        passwordView.isHidden = index == 0
    }
}
extension DMLoginController {
    @objc func loginBtnAction() {
        if self.policyBtn.isSelected == false {
            IDToast.id_show(msg: "login_selected_agreement_toast".localized)
            return
        }
        if segmentedView.selectedIndex == 0 {
            codeLogin()
        } else {
            passwordLogin()
        }
    }
    func codeLogin() {
        let phone = phoneView.phoneField.text
        if (isBlank(str: phone)) {
            IDToast.id_show(msg: "login_mobile_num_toast".localized)
            return
        }
        if phone!.isPhoneNum == false && phone!.validateEmail() == false {
            IDToast.id_show(msg: "login_mobile_num_correct_toast".localized)
            return
        }
        if (isBlank(str: phoneView.codeField.text)) {
            IDToast.id_show(msg: "login_mobile_code_toast".localized)
            return
        }
        
        loginBtn.isEnabled = false
        IDLoading.id_show(onView: self.view)
        let params = ["mobile": phoneView.phoneField.text!,
                      "smsCode": phoneView.codeField.text!,
                      "uuid": phoneView.codeUUid ?? ""]
        
        DMNetManager.shared.post(postCodeLogin, params: params) { data in
            self.loginSuccess(response: data)
        } failure: { error in
            self.loginFail()
        }
    }
    func passwordLogin() {
        let phone = passwordView.accountField.text
        if (isBlank(str: phone)) {
            IDToast.id_show(msg: "login_mobile_num_toast".localized)
            return
        }
        if phone!.isPhoneNum == false && phone!.validateEmail() == false {
            IDToast.id_show(msg: "login_mobile_num_correct_toast".localized)
            return
        }
        
        if (isBlank(str: passwordView.passwordField.text)) {
            IDToast.id_show(msg: "login_password_placeholder".localized)
            return
        }
        
        loginBtn.isEnabled = false
        IDLoading.id_show(onView: self.view)
        let params = [
            "mobile": passwordView.accountField.text!,
            "password": passwordView.passwordField.text!
        ]
        DMNetManager.shared.post(postCodeLogin, params: params) { data in
            self.loginSuccess(response: data, isPass: true)
        } failure: { error in
            self.loginFail()
        }
    }
    private func loginSuccess(response: [String: Any]?, isPass: Bool = false) {
        if let model = DMLoginModel.deserialize(from: response) {
            if model.success == true {
                DMAccountManager.shared.token = model.token
                DMAppManager.shared.switchRootViewController(isLogin: true)
            } else {
                if model.msg != nil {
                    IDToast.id_show(msg: (model.msg)!)
                }
            }
        }
        IDLoading.id_dismiss()
        self.loginBtn.isEnabled = true
    }
    private func loginFail() {
        IDToast.id_show(msg: "login_toast_fail".localized)
        IDLoading.id_dismiss()
        self.loginBtn.isEnabled = true
    }
    
    @objc func appleLoginBtnAction() {
        if #available(iOS 13.0, *) {
            if self.policyBtn.isSelected == false {
                IDToast.id_show(msg: "login_selected_agreement_toast".localized)
                return
            }
            SITApple.shared.login(self) { (user, error) in
                guard let name = user?.userID else {
                    IDToast.id_show(msg: "login_toast_fail".localized)
                    return
                }
                let params = ["mobile": name, "username": "iPhone"]
                DMNetManager.shared.post(postSocialLogin, params: params) { data in
                    self.loginSuccess(response: data)
                } failure: { error in
                    self.loginFail()
                }
            }
        }
    }
    @objc func googleLoginBtnAction() {
        if self.policyBtn.isSelected == false {
            IDToast.id_show(msg: "login_selected_agreement_toast".localized)
            return
        }
        SITGoogle.shared.login(self) { (user, error) in
            guard let name = user?.name, let email = user?.email else {
                IDToast.id_show(msg: "login_toast_fail".localized)
                return
            }
            let params = ["mobile": email, "username": name]
            DMNetManager.shared.post(postSocialLogin, params: params) { data in
                self.loginSuccess(response: data)
            } failure: { error in
                self.loginFail()
            }
        }
    }
    @objc func policyBtnActionAction() {
        policyBtn.isSelected = !policyBtn.isSelected
    }
    
//    @objc func facebookLoginBtnAction() {
//        SITFacebook().login(self) { (user, error) in
//            if user == nil {
//                IDToast.id_show(msg: "login_toast_fail".localized)
//                return
//            }
//            //SITLogin.requestGetUserToken(platform: platform, user: user, loadingView: loadingView, result: result)
//        }
//    }
}


extension DMLoginController {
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

extension DMLoginController: UIDocumentInteractionControllerDelegate {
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
