//
//  DMVoiceTopView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/29.
//

import UIKit
import MarqueeLabel

class DMVoiceTopCell: UICollectionViewCell {
    
    var model: DMVoiceTypeModel? {
        didSet {
            self.titleLabel.text = " " + (model?.name ?? "") + " "
            self.image.setImageWithUrlStr(url: model?.img)
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        if isArabian() {
            titleLabel.type = .rightLeft
        }
        
        titleLabel.font = .boldSystemFont(ofSize: 15)
        titleLabel.textColor = UIColor(hexString: "#0F0F0F")
        titleLabel.textAlignment = .center
        titleLabel.animationDelay = 1
        titleLabel.speed = .rate(30)
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(image)
        
        image.contentMode = .scaleAspectFit
        image.layer.masksToBounds = true

        image.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(11)
            make.centerX.equalToSuperview()
            make.width.equalTo(32)
            make.height.equalTo(26)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(image.snp.bottom).offset(11)
            make.leading.equalToSuperview().offset(2)
            make.trailing.equalToSuperview().offset(-2)
            make.centerX.equalToSuperview()
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    lazy var titleLabel = MarqueeLabel()
//    lazy var titleLabel: UILabel = {
//        let label = UILabel()
//        label.textColor = UIColor(hexString: "#0F0F0F")
//        label.font = .boldSystemFont(ofSize: 15)
//        label.textAlignment = .center
//        return label
//    }()
    lazy var image = UIImageView()
}


class DMVoiceTopView: DMBgView {
    
    var types: [DMVoiceTypeModel]?

    override init(frame: CGRect) {
        super.init(frame: frame)

        addSubview(collectionView)
        collectionView.snp.makeConstraints { maker in
            maker.leading.equalTo(self)
            maker.trailing.equalTo(self)
            maker.top.bottom.equalToSuperview()
        }
        requestTVoiceTypeIconList()
    }
    
    func requestTVoiceTypeIconList() {
        DMNetManager.shared.get(getTVoiceTypeIconList, params: nil) { data in
            if let model = DMVoiceTypeListModel.deserialize(from: data) {
                if model.success == true {
                    self.types = model.data
                    self.collectionView.reloadData()
                }
            }
        } failure: { error in
            
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    lazy var collectionView : UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        layout.itemSize = CGSize(width: floor((kScreenWidth - 16 * 2) / 4.0), height: 75)
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.layer.masksToBounds = false
        collectionView.isScrollEnabled = false
        collectionView.register(DMVoiceTopCell.self, forCellWithReuseIdentifier: "DMVoiceTopCell")
        if #available(iOS 11.0, *) {
            collectionView.contentInsetAdjustmentBehavior = .never
        }
        return collectionView
    }()
}

extension DMVoiceTopView: UICollectionViewDelegate,UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return types?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMVoiceTopCell", for: indexPath) as! DMVoiceTopCell
        cell.model = types?[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let vc = DMVoiceTypeController()
        vc.model = types?[indexPath.row]
        UIViewController.pushViewController(vc, animated: true)
    }
}
