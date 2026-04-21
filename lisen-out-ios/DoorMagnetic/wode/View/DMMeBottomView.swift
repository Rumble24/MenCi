//
//  DMMeBottomView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/6.
//

import UIKit

class DMMeBottomView: UIView {

    let data = ["me_about".localized, "change_password_title".localized, "logout".localized, "me_feedback".localized]

    override init(frame: CGRect) {
        super.init(frame: frame)

        addSubview(collectionView)
        collectionView.snp.makeConstraints { (maker) in
            maker.edges.equalToSuperview()
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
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

extension DMMeBottomView: UICollectionViewDelegate,UICollectionViewDataSource {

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
            UIViewController.pushViewController(DMMeAboutController(), animated: true)
        }
        if indexPath.row == 1 {
            let vc = DMPasswordController()
            vc.isForget = false
            UIViewController.pushViewController(vc, animated: true)
        }
        if indexPath.row == 2 {
            IDDialog.id_show(msg: "logout_toast".localized, leftActionTitle: "comm_no".localized, rightActionTitle: "comm_yes".localized) {
            } rightHandler: {
                DMNetManager.shared.get(getUserLogout, params: nil) { data in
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
        if indexPath.row == 3 {
            UIViewController.pushViewController(DMFeedBackController(), animated: true)
        }
    }
}
