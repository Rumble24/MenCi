//
//  SceneController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/27.
//

import UIKit
import MJRefresh

// 选择设备
class SceneController: DMBaseController {
    var data: [DMSceneDeviceModel]? {
        didSet {
            guard let data = data else {
                return
            }
            titles.removeAll()
            for device in data {
                if let name = device.name {
                    titles.append(name)
                }
            }
            dropMenu.reloadData()
        }
    }
    
    var subList: [DMVoiceTypeModel]?
    
    var titles: [String] = []
    var selectedIndex: Int = 0
    
    override func viewWillAppear(_ animated: Bool) {
        if self.isLoad {
            getSceneListRequest()
        }
        super.viewWillAppear(animated)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addBgView()
        
        navigationItem.title = "tabbar_scene".localized

        view.addSubview(collectionView)

        view.addSubview(dropMenu)
        dropMenu.addSubview(arrow)
        
        dropMenu.snp.makeConstraints { maker in
            maker.top.equalTo(view).offset(kNaviHeight)
            maker.leading.equalTo(view).offset(16)
            maker.trailing.equalTo(view).offset(-16)
            maker.height.equalTo(40)
        }
        arrow.snp.makeConstraints { maker in
            maker.centerY.equalToSuperview()
            maker.trailing.equalToSuperview().offset(-10)
            maker.height.width.equalTo(20)
        }
        collectionView.snp.makeConstraints { maker in
            maker.top.equalTo(dropMenu.snp.bottom).offset(16)
            maker.leading.equalTo(view).offset(16)
            maker.trailing.equalTo(view).offset(-16)
            maker.bottom.equalToSuperview()
        }
        
        getSceneListRequest()
        
        // 刷新当前的 情景
        NotificationCenter.default.addObserver(self, selector: #selector(updateScenceDetail), name: Notification.Name(kCreateScence), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(deviceInfoUpdateNeedRequest), name: Notification.Name(kDeviceInfoUpdateNeedRequest), object: nil)

        let header = MJRefreshNormalHeader()
        header.setRefreshingTarget(self, refreshingAction: #selector(updateScenceDetail))
        self.collectionView.mj_header = header
    }
    
    lazy var dropMenu: SwiftDropMenuListView = {
        let dropMenu = SwiftDropMenuListView(frame: CGRect(x: 0, y: 0, width: 50, height: 40))
        dropMenu.backgroundColor = DM5390BC
        dropMenu.numberOfMaxRows = 5
        dropMenu.dataSource = self
        dropMenu.delegate = self
        dropMenu.layer.cornerRadius = 4
        dropMenu.layer.masksToBounds = true
        return dropMenu
    }()
    
    lazy var arrow = UIImageView(loacalImageStr: "scene_arrow")
    
    lazy var collectionView : UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        layout.itemSize = CGSize(width: floor((kScreenWidth - 16 * 3) / 2.0), height: 70)
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.layer.masksToBounds = true
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 6, right: 0)
        collectionView.register(DMQingJingCell.self, forCellWithReuseIdentifier: "DMQingJingCell")
        if #available(iOS 11.0, *) {
            collectionView.contentInsetAdjustmentBehavior = .never
        }
        return collectionView
    }()
    
    
    @objc func deviceInfoUpdateNeedRequest() {
        self.selectedIndex = 0;
        getSceneListRequest()
    }
    
    
    func getSceneListRequest() {
        DMNetManager.shared.get(getSceneList, params: nil) { data in
            if let model = DMSceneDevicesModel.deserialize(from: data) {
                if model.success == true {
                    self.data = model.data
                    
                    // 获取第一条数据
                    let count = model.data?.count ?? 0
                    if count == 0 { return }
                    let index = self.selectedIndex < count ? self.selectedIndex : 0
                    if let device = model.data?[index] {
                        self.dropMenu.setTitle(device.name, for: .normal)
                        self.collectionView.mj_header?.beginRefreshing()
                    }
                }
            }
        } failure: { error in
            
        }
    }
    func getTSceneListRequest(device: DMSceneDeviceModel?) {
        requestScenceDetail(equipmentid: device?.equipmentid)
    }
    
    @objc func updateScenceDetail() {
        requestScenceDetail(equipmentid: data?[selectedIndex].equipmentid)
    }
    
    private func requestScenceDetail(equipmentid: Int32?) {
        var url:String?
        if equipmentid != nil {
            url = getTSceneList + "\(equipmentid!)"
        } else {
            url = getTSceneList + "default"
        }
        DMNetManager.shared.get(url!, params: nil) { data in
            if let model = DMVoiceTypeListModel.deserialize(from: data) {
                if model.success == true {
                    self.subList = model.data
                    self.subList?.last?.isCreate = true
                    self.collectionView.reloadData()
                }
            }
            self.collectionView.mj_header?.endRefreshing()
        } failure: { error in
            self.collectionView.mj_header?.endRefreshing()
        }
    }
    
}

extension SceneController: UICollectionViewDelegate,UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.subList?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMQingJingCell", for: indexPath) as! DMQingJingCell
        cell.model = subList?[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let vc = DMSceneEditController()
        vc.model = subList?[indexPath.row]
        vc.device = data?[selectedIndex]
        UIViewController.pushViewController(vc, animated: true)
    }
}
extension SceneController: SwiftDropMenuListViewDataSource, SwiftDropMenuListViewDelegate {
    func numberOfItems(in menu: SwiftDropMenuListView) -> Int {
        return self.titles.count
    }
    
    func dropMenu(_ menu: SwiftDropMenuListView, titleForItemAt index: Int) -> String {
        return self.titles[index]
    }
    
    func heightOfRow(in menu: SwiftDropMenuListView) -> CGFloat {
        return 40.0
    }
    
    func indexOfSelectedItem(in menu: SwiftDropMenuListView) -> Int {
        return selectedIndex
    }
    
    func numberOfColumns(in menu: SwiftDropMenuListView) -> Int {
        return 2
    }
    func dropMenu(_ menu: SwiftDropMenuListView, didSelectItem: String?, atIndex index: Int) {
        self.selectedIndex = index
        self.dropMenu.setTitle(self.data?[index].name, for: .normal)
        self.collectionView.mj_header?.beginRefreshing()
    }
}

