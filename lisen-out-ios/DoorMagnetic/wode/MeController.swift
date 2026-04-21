//
//  MeController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/27.
//

import UIKit

class MeController: DMBaseController {

    override func viewWillAppear(_ animated: Bool) {
        if self.isLoad {
            topBanner.getBannerInfo()
        }
        super.viewWillAppear(animated)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        createView()
        
        userChange()
        
        NotificationCenter.default.addObserver(self, selector: #selector(userChange), name: Notification.Name(kUserDataUpdate), object: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.post(name: Notification.Name(kVudioPause), object: nil,userInfo: nil)
    }
    
    private lazy var headerImage = UIImageView()
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .mediumFont(ofSize: 18)
        label.text = "login_get_code".localized
        label.textAlignment = isArabian() ? .left : .right
        return label
    }()
    private lazy var changeNameBtn : UIButton = {
        let btn = UIButton(imageStr: "me_change_name")
        btn.addTarget(self, action: #selector(changeNameBtnAction), for: .touchUpInside)
        return btn
    }()
    private lazy var logoutBtn : UIButton = {
        let btn = UIButton(type: .custom)
        btn.setImage(UIImage.flipped(name: "logout"), for: .normal)
        btn.addTarget(self, action: #selector(logoutBtnAction), for: .touchUpInside)
        return btn
    }()
    
    
    lazy var topBanner = DMBannerView()
    lazy var bottomView = DMMeBottomView()
}

extension MeController {
    func createView() {
        addBgView()
        
        navigationItem.title = "tabbar_tongyong".localized
        
        changeNameBtn.isHidden = true
        
        headerImage.image = UIImage(named: "default_header")

        view.addSubview(headerImage)
        view.addSubview(nameLabel)
        view.addSubview(changeNameBtn)
        view.addSubview(logoutBtn)
        view.addSubview(topBanner)
        view.addSubview(bottomView)
        
        headerImage.snp.makeConstraints { (maker) in
            maker.top.equalTo(view.snp.top).offset(kNaviHeight + 18)
            maker.leading.equalTo(view).offset(18)
            maker.width.height.equalTo(64)
        }
        nameLabel.snp.makeConstraints { (maker) in
            maker.leading.equalTo(headerImage.snp.trailing).offset(18)
            maker.centerY.equalTo(headerImage)
            maker.width.lessThanOrEqualTo(kScreenWidth - 100 - 18 - 8 - 16)
        }
        changeNameBtn.snp.makeConstraints { (maker) in
            maker.leading.equalTo(nameLabel.snp.trailing).offset(18)
            maker.centerY.equalTo(headerImage)
            maker.width.height.equalTo(18)
        }
        logoutBtn.snp.makeConstraints { (maker) in
            maker.centerY.equalTo(headerImage)
            maker.width.height.equalTo(18)
            maker.trailing.equalToSuperview().offset(-16)
        }
        topBanner.snp.makeConstraints { (maker) in
            maker.leading.equalTo(view)
            maker.trailing.equalTo(view)
            maker.height.equalTo(mainTopH)
            maker.top.equalTo(headerImage.snp.bottom).offset(20)
        }
        
        bottomView.snp.makeConstraints { (maker) in
            maker.leading.equalTo(view)
            maker.trailing.equalTo(view)
            maker.bottom.equalToSuperview()
            maker.top.equalTo(topBanner.snp.bottom)
        }
    }
}


extension MeController {
    @objc func userChange() {
        self.nameLabel.text = DMAccountManager.shared.user?.userName
    }
    @objc func changeNameBtnAction() {
        
    }
    
    @objc func logoutBtnAction() {
        IDDialog.id_show(msg: "me_logout_tip".localized, leftActionTitle: "comm_no".localized, rightActionTitle: "comm_yes".localized) {
        } rightHandler: {
            // 1.调接口 我们要退出登录
            DMNetManager.shared.post(postLogout, params: nil) { data in
                if let model = DMBaseModel.deserialize(from: data) {
                    if model.success == true {
                        // 2.打卡登录页面
                        DMNetManager.shared.loseLogin()
                    } else if model.msg != nil {
                        IDToast.id_show(msg: (model.msg)!)
                    }
                }
            } failure: { error in
                IDToast.id_show(msg: "comm_failure".localized)
            }
        }
    }
}
