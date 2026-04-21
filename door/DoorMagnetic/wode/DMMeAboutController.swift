//
//  DMMeAboutController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/6.
//

import UIKit
import Alamofire

class DMMeAboutController: DMBaseController {

    var firmwar:DMFirmwareModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        createView()
    }
    
    private lazy var headerImage = UIImageView()
    private lazy var versionLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "login_get_code".localized
        label.textAlignment = isArabian() ? .left : .right
        return label
    }()
    
    lazy var bottomView = DMAboutBottomView()

}

extension DMMeAboutController {
    func createView() {
        
        addBgView()
        title = "me_about".localized
        
        headerImage.image = UIImage(named: "default_header")
        versionLabel.text = "V" + DMAppManager.shared.appVersion()

        view.addSubview(headerImage)
        view.addSubview(versionLabel)
        view.addSubview(bottomView)
        
        headerImage.snp.makeConstraints { (maker) in
            maker.top.equalTo(view.snp.top).offset(kNaviHeight + 46)
            maker.centerX.equalToSuperview()
            maker.width.height.equalTo(80)
        }
        versionLabel.snp.makeConstraints { (maker) in
            maker.top.equalTo(headerImage.snp.bottom).offset(8)
            maker.centerX.equalToSuperview()
        }
        
        bottomView.snp.makeConstraints { (maker) in
            maker.leading.equalTo(view)
            maker.trailing.equalTo(view)
            maker.bottom.equalToSuperview()
            maker.top.equalTo(versionLabel.snp.bottom).offset(80)
        }
        bottomView.banbenClick = { [weak self] in
            if let model = self?.firmwar {
                let vc = DMBanbenController()
                vc.model = model
                self?.navigationController?.pushViewController(vc, animated: true)
            }
        }
        bottomView.xieyiClick = { [weak self] in
            self?.openFile(url: getUserAgreement)
        }
        bottomView.zhengceClick = { [weak self] in
            self?.openFile(url: getPrivacyPolicy)
        }
        bottomView.shuomingClick = { [weak self] in
            self?.openFile(url: getUserManual)
        }
        
        requestFirmwareInfo()
    }
}

extension DMMeAboutController {
    func requestFirmwareInfo() {
        DMNetManager.shared.get(getFirmwareInfo, params: nil) { data in
            if let model = DMFirmwareModel.deserialize(from: data) {
                self.firmwar = model
                self.bottomView.setBanben(text: model.versionNumber)
            }
        } failure: { error in
            
        }
    }
    
    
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

extension DMMeAboutController: UIDocumentInteractionControllerDelegate {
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
    
    func documentInteractionControllerDidEndPreview(_ controller: UIDocumentInteractionController) {
        UIBarButtonItem.appearance().tintColor = UIColor.white
        setNavigation()
    }
}
