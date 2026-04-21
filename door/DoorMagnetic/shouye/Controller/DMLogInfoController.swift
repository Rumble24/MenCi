//
//  DMLogInfoController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/7.
//

import UIKit

class DMLogInfoCell: UICollectionViewCell {
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        recordLabel.text = "main_deviceInfo_on".localized

        addSubview(nameLabel)
        addSubview(recordLabel)
        addSubview(line)
        
        nameLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(26)
        }
        recordLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().offset(-40)
        }
        line.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
            make.height.equalTo(1)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = .systemFont(ofSize: 15)
        label.textAlignment = isArabian() ? .right : .left
        return label
    }()
    lazy var recordLabel: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = .boldSystemFont(ofSize: 12)
        label.textAlignment = isArabian() ? .left : .right
        return label
    }()
    lazy var line = UIView(bgColor: UIColor(hexString: "#5390BC", alpha: 0.3))
}

class DMLogInfoController: DMBaseController {

    var model: DMDeviceModel?
    var data: [String]?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        addBgView()
        
        title = "main_deviceInfo_record".localized

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.bottom.leading.trailing.equalToSuperview()
            make.top.equalToSuperview().offset(kNaviHeight)
        }
        
        getSceneListRequest()
    }
    
    lazy var collectionView : UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        layout.itemSize = CGSize(width: UIScreen.main.bounds.width, height: 48)
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.layer.masksToBounds = false
        collectionView.contentInset = UIEdgeInsets(top: 6, left: 0, bottom: kAdaptTabHeight, right: 0)
        collectionView.register(DMLogInfoCell.self, forCellWithReuseIdentifier: "DMLogInfoCell")
        if #available(iOS 11.0, *) {
            collectionView.contentInsetAdjustmentBehavior = .never
        }
        return collectionView
    }()
    
    func getSceneListRequest() {
        guard let imsi = model?.imsi else {
            return
        }
        DMNetManager.shared.get(getAlarmLogInfo + imsi, params: nil) { data in
            if let model = DMDeviceLogInfoModel.deserialize(from: data) {
                if model.success == true {
                    self.data = model.data
                    self.collectionView.reloadData()
                }
            }
        } failure: { error in
            
        }
    }
}


extension DMLogInfoController: UICollectionViewDelegate,UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.data?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMLogInfoCell", for: indexPath) as! DMLogInfoCell
        cell.nameLabel.text = self.data?[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
 
    }
}
