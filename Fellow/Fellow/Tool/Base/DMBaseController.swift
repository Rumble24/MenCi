//
//  DMBaseController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/27.
//

import UIKit
import SnapKit

class DMBaseController: UIViewController {

    var statusBarStyle: UIStatusBarStyle? {
        didSet {
            self.setNeedsStatusBarAppearanceUpdate()
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return self.statusBarStyle ?? .default
    }
    
    var isLoad = false
        
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        setNavigation()
        
        if self.navigationController?.children.count ?? 0 > 1 {
            addBackBtn()
        }
    }
    
    func setNavigation() {
        if #available(iOS 13.0, *) {
            let navibarAppearance = UINavigationBarAppearance()
            navibarAppearance.configureWithOpaqueBackground()
            navibarAppearance.backgroundColor = DMB4C8D6
            //透明后去掉导航栏底部的黑色边框
            navibarAppearance.shadowImage = UIImage()
            navibarAppearance.shadowColor = UIColor.clear
            //设置字体的颜色和大小
            navibarAppearance.titleTextAttributes = [
                .foregroundColor:UIColor.white,
                .font:UIFont.monospacedSystemFont(ofSize: 24, weight: .bold)
            ]
            if let img = UIImage(named: "common_back")?.withRenderingMode(.alwaysOriginal) {
                navibarAppearance.setBackIndicatorImage(img, transitionMaskImage: img)
            }
            navigationController?.navigationBar.standardAppearance = navibarAppearance
            navigationController?.navigationBar.compactAppearance = navibarAppearance
            navigationController?.navigationBar.scrollEdgeAppearance = navibarAppearance
        } else {
            navigationController?.navigationBar.backgroundColor = DMB4C8D6
            navigationController?.navigationBar.barTintColor = DMB4C8D6
            navigationController?.navigationBar.titleTextAttributes = [
                .foregroundColor:UIColor.white,
                .font:UIFont.boldSystemFont(ofSize: 24)
            ]
        }
    }
    
    func addBackBtn() {
        let image = UIImage.flipped(name: "common_back")?.withRenderingMode(.alwaysOriginal)
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(backItemAction))
    }
    
    @objc func backItemAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func addBgView() {
        let bg = UIView()
        bg.backgroundColor = UIColor.dm_blendedColor(colors1: DMB4C8D6, colors2: .white, size: kScreenBounds.size)
        view.addSubview(bg)
        bg.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(kNaviHeight - 1)
            make.leading.trailing.bottom.equalToSuperview()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        isLoad = true
        viewWillAppearHandleNav(animated)
    }
    
    func viewWillAppearHandleNav(_ animated: Bool) {
        
        /// 隐藏/显示导航栏的修改
        let hiddenNavArr = DMAppStyleConfig.shared.getHiddenNavigationBarArr()
        
        if (self.parent is NavigationController)  {
            if hiddenNavArr.contains(self.nameOfClass) {
                if self.navigationController?.isNavigationBarHidden == false {
                    self.navigationController?.setNavigationBarHidden(true, animated: animated)
                }
            } else {
                if self.navigationController?.isNavigationBarHidden == true {
                    self.navigationController?.setNavigationBarHidden(false, animated: animated)
                }
            }
        }
        
        /// 导航栏是否不透明设置
        let translucentNoArr = DMAppStyleConfig.shared.getBarTranslucentNoArr()
        if (self.parent is NavigationController)  {
            if translucentNoArr.contains(self.nameOfClass) {
                if self.navigationController?.navigationBar.isTranslucent == true {
                    self.navigationController?.navigationBar.isTranslucent = false
                }
            } else {
                if self.navigationController?.navigationBar.isTranslucent == false {
                    self.navigationController?.navigationBar.isTranslucent = true
                }
            }
        }
        
        /// 白色的状态栏设置
        let whiteNavArr = DMAppStyleConfig.shared.getStatusBarWhiteArr()
        if whiteNavArr.contains(self.nameOfClass) {
            if self.statusBarStyle != .lightContent {
                self.statusBarStyle = .lightContent
            }
        } else {
            if #available(iOS 13.0, *) {
                if self.statusBarStyle != .darkContent {
                    self.statusBarStyle = .darkContent
                }
            } else {
                if self.statusBarStyle != .default {
                    self.statusBarStyle = .default
                }
            }
        }
    }
}
