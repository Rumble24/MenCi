//
//  DMBannerView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/6.
//

import UIKit
import JXPageControl

class DMBannerView: UIView {

    var data: [DMBannerModel]?

    override init(frame: CGRect) {
        super.init(frame: frame)

        addSubview(topBanner)
        topBanner.snp.makeConstraints { (maker) in
            maker.edges.equalToSuperview()
        }
        
        getBannerInfo()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    lazy var topBanner: JXBanner = {
        let banner = JXBanner()
        banner.indentify = "topBanner"
        banner.backgroundColor = UIColor.clear
        banner.placeholderImgView.image = UIImage(named: "banner_placeholder")
        banner.delegate = self
        banner.dataSource = self
        return banner
    }()
    
    func getBannerInfo() {
        DMNetManager.shared.get(getBaneer, params: nil) { data in
            if let model = DMBannersModel.deserialize(from: data) {
                if model.success == true {
                    self.data = model.data
                    self.topBanner.reloadView()
                }
            }
        } failure: { error in
            
        }
    }
}

//MARK:- JXBannerDataSource
extension DMBannerView: JXBannerDataSource {
    
    // 注册重用Cell标识
    func jxBanner(_ banner: JXBannerType) -> (JXBannerCellRegister) {
        return JXBannerCellRegister(type: DMMainTopCell.self, reuseIdentifier: "DMMainTopCell")
    }
    
    // 轮播总数
    func jxBanner(numberOfItems banner: JXBannerType) -> Int {
        if self.data == nil || self.data?.count == 0 {
            return 1
        }
        return self.data!.count
    }
    
    // 轮播cell内容设置
    func jxBanner(_ banner: JXBannerType, cellForItemAt index: Int, cell: UICollectionViewCell) -> UICollectionViewCell {
        let tempCell: DMMainTopCell = cell as! DMMainTopCell
        if self.data?.count ?? 0 > 0 {
            tempCell.model = self.data?[index]
        }
        tempCell.scrollBlock = { [weak self] (state) in
            if state == false {
                self?.topBanner.stop()
            }
        }
        return tempCell
    }
    
    func jxBanner(_ banner: JXBannerType, params: JXBannerParams) -> JXBannerParams {
        return params
    }
    
    // banner基本设置（可选）
    func jxBanner(_ banner: JXBannerType,layoutParams: JXBannerLayoutParams) -> JXBannerLayoutParams {
        return layoutParams
            .itemSize(CGSize(width: UIScreen.main.bounds.width, height: (kScreenWidth - 32) * 300 / 750.0 + 16))
            .itemSpacing(0)
    }
    
    func jxBanner(pageControl banner: JXBannerType, numberOfPages: Int, coverView: UIView, builder: JXBannerPageControlBuilder) -> JXBannerPageControlBuilder {
        let pageControl = JXPageControlScale()
        pageControl.contentMode = .center
        pageControl.activeSize = CGSize(width: 6, height: 6)
        pageControl.inactiveSize = CGSize(width: 6, height: 6)
        pageControl.activeColor = UIColor.black
        pageControl.inactiveColor = UIColor.lightGray
        pageControl.columnSpacing = 6
        pageControl.isAnimation = true
        builder.pageControl = pageControl
        builder.layout = {
            pageControl.snp.makeConstraints { (maker) in
                maker.leading.right.equalTo(coverView)
                maker.bottom.equalTo(coverView.snp.bottom).offset(-16)
                maker.height.equalTo(20)
            }
        }
        return builder
    }
}

//MARK:- JXBannerDelegate
extension DMBannerView: JXBannerDelegate {
    
    // 点击cell回调
    public func jxBanner(_ banner: JXBannerType, didSelectItemAt index: Int) {
        print(index)
        let model = data?[index]
        if model?.bannerType != "1", let url = model?.bannerUrl, url.isEmpty == false {
            let vc = DMWebViewController()
            vc.url = url
            UIViewController.pushViewController(vc, animated: true)
        }
    }
    
    func jxBanner(_ banner: JXBannerType, center index: Int) {
        
    }
    
}
