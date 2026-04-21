//
//  MainController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/27.
//

import UIKit
import SnapKit

class MainController: DMBaseController {
    
    var data: [DMDeviceModel]?
    
    override func viewWillAppear(_ animated: Bool) {
        if self.isLoad {
            getDeviceListRequest()
            topBanner.getBannerInfo()
            centerView.getRollingNotificationsRequest()
        }
        super.viewWillAppear(animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.post(name: Notification.Name(kVudioPause), object: nil,userInfo: nil)
    }
        
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationItem.title = "tabbar_menci".localized
        
        view.backgroundColor = DMB4C8D6
        mainBottomH = kScreenHeight - kNaviHeight - mainTopH - CGFloat(centerView.centerH) - 8 - kTabBarHeight

        // 750 × 300
        // kscreen
        view.addSubview(topBanner)
        topBanner.snp.makeConstraints { (maker) in
            maker.leading.equalTo(view)
            maker.trailing.equalTo(view)
            maker.height.equalTo(mainTopH)
            maker.top.equalTo(view.snp.top).offset(kNaviHeight)
        }
        
        view.addSubview(centerView)
        centerView.snp.makeConstraints { (maker) in
            maker.top.equalTo(topBanner.snp.bottom)
            maker.leading.equalTo(view)
            maker.trailing.equalTo(view)
            maker.height.equalTo(centerView.centerH)
        }

        view.addSubview(bottomBanner)
        bottomBanner.snp.makeConstraints { (maker) in
            maker.top.equalTo(centerView.snp.bottom)
            maker.leading.equalTo(view)
            maker.trailing.equalTo(view)
            maker.height.equalTo(mainBottomH)
        }
        
        getDeviceListRequest()
        
        NotificationCenter.default.addObserver(self, selector: #selector(deviceInfoUpdateNeedRequest), name: Notification.Name(kDeviceInfoUpdateNeedRequest), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(deviceInfoUpdate), name: Notification.Name(kDeviceInfoUpdate), object: nil)
    }
    
    lazy var topBanner = DMBannerView()
    lazy var bottomBanner: JXBanner = {
        let banner = JXBanner()
        banner.indentify = "bottomBanner"
        banner.backgroundColor = UIColor.clear
        banner.placeholderImgView.image = UIImage(named: "banner_placeholder")
        banner.delegate = self
        banner.dataSource = self
        return banner
    }()
    lazy var centerView = DMMainCenterView()

    @objc func deviceInfoUpdateNeedRequest() {
        getDeviceListRequest()
    }
    @objc func deviceInfoUpdate() {
        self.bottomBanner.reloadView()
    }
    
    func getDeviceListRequest() {
        DMNetManager.shared.get(getDeviceList, params: nil) { data in
            if let model = DMDeviceListModel.deserialize(from: data) {
                if model.success == true {
                    self.data = model.data
                    self.bottomBanner.reloadView()
                }
            }
        } failure: { error in
            
        }
    }
}

//MARK:- JXBannerDataSource
extension MainController: JXBannerDataSource {
    
    // 注册重用Cell标识
    func jxBanner(_ banner: JXBannerType) -> (JXBannerCellRegister) {
        return JXBannerCellRegister(type: DMMainBottomCell.self, reuseIdentifier: "DMMainBottomCell")
    }
    
    // 轮播总数
    func jxBanner(numberOfItems banner: JXBannerType) -> Int {
        if self.data == nil || self.data?.count == 0 {
            return 1
        }
        return self.data!.count
    }
    
    func jxBanner(_ banner: JXBannerType, params: JXBannerParams) -> JXBannerParams {
        return params.isAutoPlay(false).isShowPageControl(false)
    }
    
    // 轮播cell内容设置
    func jxBanner(_ banner: JXBannerType, cellForItemAt index: Int, cell: UICollectionViewCell) -> UICollectionViewCell {
        let tempCell: DMMainBottomCell = cell as! DMMainBottomCell
        if self.data?.count ?? 0 > 0 {
            tempCell.model = self.data?[index]
        } else {
            tempCell.model = nil
        }
        return tempCell
    }
    
    // banner基本设置（可选）
    func jxBanner(_ banner: JXBannerType,layoutParams: JXBannerLayoutParams) -> JXBannerLayoutParams {
        return layoutParams
            .layoutType(JXBannerTransformLinear())
            .itemSize(CGSize(width: UIScreen.main.bounds.width - 60, height: mainBottomH))
            .itemSpacing(20)
            .rateOfChange(0.2)
            .minimumScale(0.7)
            .rateHorisonMargin(0.5)
            .minimumAlpha(0.8)
    }
}

//MARK:- JXBannerDelegate
extension MainController: JXBannerDelegate {
    
    // 点击cell回调
    func jxBanner(_ banner: JXBannerType, didSelectItemAt index: Int) {
        if self.data?.count ?? 0 > 0 {
            let vc = DMDeviceInfoController()
            vc.model = self.data?[index]
            UIViewController.pushViewController(vc, animated: true)
        }
    }
    
    func jxBanner(_ banner: JXBannerType, centerIndex: Int, centerCell: UICollectionViewCell) {
        //IDToastManager.share.cancelAll()
    }
    
    
}

