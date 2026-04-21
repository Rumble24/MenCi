//
//  DMChooseVoicePopView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/17.
//

import UIKit

class DMChooseVoicePopView: UIView {

    var chooseResult: ((DMVoiceModel?) -> Void)?

    weak var popView: SLSlidePopView?
    var num:Int = 0
    
    var model: DMVoiceTypeModel? {
        didSet {
            requstPresetList()
        }
    }
    
    var sceneVoiceId: Int?
    
    var data: [DMVoiceModel]?
    
    static func showChooseVoicePopView(model: DMVoiceTypeModel?, sceneVoiceId: Int?) -> DMChooseVoicePopView {
        let h = 462 + kAdaptTabHeight
        let content = DMChooseVoicePopView.init(frame: CGRect(x: 0, y: kScreenHeight - h, width: kScreenWidth, height: h))
        let popView = SLSlidePopView.init(frame: kScreenBounds, contentView: content)
        popView.contentDragDismissEnable = false
        popView.hasMaskBackgroundColor = true
        popView.showFrom(fromView: getRootControllerView(), completion: nil)
        content.popView = popView
        content.model = model
        content.sceneVoiceId = sceneVoiceId
        return content
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        backgroundColor = .white
        layer.mask = CALayer.dm_clipCornerLayer(corner: [.topLeft,.topRight], cornerRadius: kPopViewRadius, frame: self.bounds)
                
        addSubview(topLine)
        addSubview(collectionView)

        topLine.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.width.equalTo(100)
            make.height.equalTo(5)
            make.centerX.equalToSuperview()
        }
        
        collectionView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12 + 2 + 12)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    lazy var topLine = UIView(bgColor: UIColor(hexString: "#5390BC", alpha: 0.3), cornerRadius: 2.5)
    lazy var collectionView : UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: kScreenWidth-16-16, height: 100)
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame:.zero, collectionViewLayout: layout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        //collectionView.layer.masksToBounds = false
        collectionView.register(DMChooseVoiceCell.self, forCellWithReuseIdentifier: "DMChooseVoiceCell")
        return collectionView
    }()
}

extension DMChooseVoicePopView: UICollectionViewDelegate, UICollectionViewDataSource {
    func requstPresetList() {
        var url = getVoiceList + "\(model?.id ?? 0)"
        if model?.id == 223 {
            url = getVoiceList + "\(DMAccountManager.shared.user?.userId ?? 0)"
        }
        DMNetManager.shared.get(url, params: nil) { data in
            if let model = DMVoiceListModel.deserialize(from: data) {
                if model.success == true {
                    self.data = model.data
                    self.collectionView.reloadData()
                }
            }
            self.collectionView.mj_header?.endRefreshing()
        } failure: { error in
            self.collectionView.mj_header?.endRefreshing()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data?.count ?? 0
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMChooseVoiceCell", for: indexPath) as! DMChooseVoiceCell
        cell.sceneVoiceId = self.sceneVoiceId
        cell.model = data?[indexPath.row]
        return cell
    }
    
//    func collectionView(_ collectionView: UICollectionView, shouldHighlightItemAt indexPath: IndexPath) -> Bool {
//        return false
//    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let data = data else {
            return
        }
        for item in data {
            item.isSelected = false
        }
        data[indexPath.row].isSelected = true
        self.collectionView.reloadData()
        
        DMAudioPlayer.shared.pause()
        
        self.chooseResult?(data[indexPath.row])
        
        self.popView?.dismiss()
    }
}
