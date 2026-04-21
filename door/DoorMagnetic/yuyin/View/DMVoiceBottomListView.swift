//
//  AIWorkListView.swift
//  Runner
//
//  Created by BigPeng on 2023/8/31.
//

import UIKit
import MJRefresh
import JXSegmentedView


class DMVoiceBottomListView: UIView {
    
    var type: Int = 0
    
    var data: [DMVoiceModel]?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.setupUI()
        
        self.collectionView.mj_header?.beginRefreshing()
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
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
        collectionView.layer.masksToBounds = false
        collectionView.contentInset = UIEdgeInsets(top: 6, left: 0, bottom: 6, right: 0)
        collectionView.register(DMVoiceBottomCell.self, forCellWithReuseIdentifier: "DMVoiceBottomCell")
        return collectionView
    }()
    
    func setupUI() {
        self.addSubview(collectionView)
        self.collectionView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(0)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.bottom.equalToSuperview()
        }
        
        let header = MJRefreshNormalHeader()
        header.setRefreshingTarget(self, refreshingAction: #selector(headerPullRefresh))
        self.collectionView.mj_header = header
    }
}

extension DMVoiceBottomListView {
    @objc func headerPullRefresh() {
        requstPresetList(isHeader: true)
    }
    func requstPresetList(isHeader: Bool) {
        let url = getRecommendHotList + "\(type)"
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
}

extension DMVoiceBottomListView: UICollectionViewDelegate, UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data?.count ?? 0
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMVoiceBottomCell", for: indexPath) as! DMVoiceBottomCell
        cell.model = data?[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, shouldHighlightItemAt indexPath: IndexPath) -> Bool {
        return false
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        //let voiceModel = data?[indexPath.row]


    }
}


extension DMVoiceBottomListView: JXSegmentedListContainerViewListDelegate {
    func listView() -> UIView {
        return self
    }
}
