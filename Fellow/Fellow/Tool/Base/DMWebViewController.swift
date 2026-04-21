//
//  DMWebViewController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/16.
//

import UIKit
import WebKit
import SnapKit

class DMWebViewController: DMBaseController {
    
    var content: String?
    var tit: String?
    
    var url: String?
    
    var webview = WKWebView()
    
    override func viewDidLoad() {
      super.viewDidLoad()
        
        view.addSubview(closeBtn)
        view.addSubview(titleLabel)
        closeBtn.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(kAdaptNaviHeight)
            make.leading.equalToSuperview().offset(6)
            make.height.width.equalTo(44)
        }
        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalTo(closeBtn)
            make.height.equalTo(36)
        }
        
        titleLabel.text = tit
        
        webview = WKWebView()
        self.view.addSubview(webview)
        webview.snp.makeConstraints { make in
            make.top.equalTo(view.snp.top).offset(kNaviHeight)
            make.leading.bottom.trailing.equalToSuperview()
        }
        
        if let content = content {
            webview.loadHTMLString(content, baseURL: nil)
        } else if let urlString = url {
            if let requesturl = URL(string: urlString) {
                let request = URLRequest(url: requesturl)
                webview.load(request)
            }
        }
    }

    //
    private lazy var closeBtn : UIButton = {
        let btn = UIButton(type: .custom)
        btn.setImage(UIImage.flipped(name: "register_close"), for: .normal)
        btn.addTarget(self, action: #selector(closeBtnAction), for: .touchUpInside)
        return btn
    }()
    private var titleLabel = UILabel(font: .systemFont(ofSize: 24, weight: .medium), textColor: DM4787B5)
    
    @objc func closeBtnAction() {
        self.navigationController?.popViewController(animated: true)
    }
}
