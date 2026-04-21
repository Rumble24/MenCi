//
//  DMAboutBottomView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/6.
//

import UIKit

class DMAboutBottomView: UIView {

    let data = [
        "me_about_version".localized,
        "me_about_agreement".localized,
        "me_about_policy".localized,
        "me_about_user_manual".localized
    ]
    var banbenClick: (() -> ())?
    var xieyiClick: (() -> ())?
    var zhengceClick: (() -> ())?
    var shuomingClick: (() -> ())?

    override init(frame: CGRect) {
        super.init(frame: frame)

        addSubview(collectionView)
        collectionView.snp.makeConstraints { (maker) in
            maker.edges.equalToSuperview()
        }
    }
    
    func setBanben(text: String?) {
        if let cell = collectionView.cellForItem(at: IndexPath(row: 0, section: 0)) as? DMMeCell {
            cell.subLabel.text = text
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

extension DMAboutBottomView: UICollectionViewDelegate,UICollectionViewDataSource {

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
            self.banbenClick?()
        }
        if indexPath.row == 1 {
            self.xieyiClick?()
        }
        if indexPath.row == 2 {
            self.zhengceClick?()
        }
        if indexPath.row == 3 {
            self.shuomingClick?()
        }
    }
}
