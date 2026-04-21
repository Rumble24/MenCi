//
//  DMVoiceTypeController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/6.
//

import UIKit
import MJRefresh

class DMVoiceTypeController: DMBaseController {

    // id == 223 是我的作品
    var model: DMVoiceTypeModel?
    var data: [DMVoiceModel]?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        addBgView()
        
        self.title = model?.name
        
        view.addSubview(collectionView)
//        view.addSubview(topView)
//        topView.addSubview(searchField)
//
//        topView.snp.makeConstraints { make in
//            make.leading.equalToSuperview().offset(16)
//            make.trailing.equalToSuperview().offset(-16)
//            make.top.equalToSuperview().offset(kNaviHeight + 16)
//            make.height.equalTo(42)
//        }
//
//        searchField.snp.makeConstraints { make in
//            make.edges.equalToSuperview()
//        }
        
        collectionView.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.top.equalToSuperview().offset(kNaviHeight)
            make.bottom.equalToSuperview()
        }
        
        let header = MJRefreshNormalHeader()
        header.setRefreshingTarget(self, refreshingAction: #selector(requstPresetList))
        self.collectionView.mj_header = header
        
        header.beginRefreshing()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        DMAudioPlayer.shared.stopAudio()
    }
    
    let topView = DMBgView()
    
    private lazy var searchField : UITextField = {
        let textField = UITextField()
        textField.keyboardType = .phonePad;
        textField.delegate = self
        textField.placeholder = "voice_search_placeholder".localized;
        textField.clearButtonMode = .whileEditing

        let leftView = UIView.init(frame: CGRect(x: 0, y: 0, width: 20 + 18 + 12, height: 42))
        let img = UIImageView(loacalImageStr: "voice_search")
        img.frame = CGRect(x: 12, y: 12, width: 18, height: 18)
        leftView.addSubview(img)
        textField.leftView = leftView
        textField.leftViewMode = .always
        
        return textField
    }()

    lazy var collectionView : UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: kScreenWidth-16-16, height: 100)
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        layout.sectionInset = UIEdgeInsets.init(top: 0, left: 0, bottom: 12, right: 0)
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: CGRect(x: 0, y: 0, width: kScreenWidth, height: 140), collectionViewLayout: layout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        //collectionView.layer.masksToBounds = false
        collectionView.contentInset = UIEdgeInsets(top: 6, left: 0, bottom: 6, right: 0)
        collectionView.register(DMVoiceBottomCell.self, forCellWithReuseIdentifier: "DMVoiceBottomCell")
        return collectionView
    }()
    
}

extension DMVoiceTypeController: UICollectionViewDelegate, UICollectionViewDataSource {
    @objc func requstPresetList() {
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
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMVoiceBottomCell", for: indexPath) as! DMVoiceBottomCell
        cell.model = data?[indexPath.row]
        cell.deleteSuccess = { [weak self] in
            self?.requstPresetList()
        }
        if model?.id == 223 {
            cell.deleteBtn.isHidden = false
        } else {
            cell.deleteBtn.isHidden = true
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {

    }
}

extension DMVoiceTypeController :UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        searchField.resignFirstResponder()
        return true
    }
}
