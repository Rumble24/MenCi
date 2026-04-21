//
//  DMSettingController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/16.
//

import UIKit

class DMSettingController: DMBaseController {

    let data = ["change_password_title".localized]

    override func viewDidLoad() {
        super.viewDidLoad()
        
        addBgView()
        title = "me_setting".localized
        
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { (maker) in
            maker.top.equalTo(view.snp.top).offset(kNaviHeight)
            maker.leading.bottom.trailing.equalToSuperview()
        }
    }
    
    lazy var collectionView : UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        layout.itemSize = CGSize(width: kScreenWidth - 32, height: 46)
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.layer.masksToBounds = false
        collectionView.contentInset = UIEdgeInsets(top: 6, left: 0, bottom: 6, right: 0)
        collectionView.register(DMMeCell.self, forCellWithReuseIdentifier: "DMMeCell")
        if #available(iOS 11.0, *) {
            collectionView.contentInsetAdjustmentBehavior = .never
        }
        return collectionView
    }()
}

extension DMSettingController: UICollectionViewDelegate,UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMMeCell", for: indexPath) as! DMMeCell
        cell.titleLabel.text = data[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.row == 0 {
            let vc = DMPasswordController()
            vc.isForget = false
            UIViewController.pushViewController(vc, animated: true)
        }
    }
}
