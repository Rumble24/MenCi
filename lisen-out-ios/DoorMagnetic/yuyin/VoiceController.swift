//
//  VoiceController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/27.
//

import UIKit
import JXSegmentedView

class VoiceController: DMBaseController {

    private var views: [DMVoiceBottomListView] = []
    private var titles = ["yuyin_recommend".localized,"yuyin_hot".localized]
    let listContainerViewY = kNaviHeight + 150 + 10 + 44 + 10 + 10

    override func viewWillAppear(_ animated: Bool) {
        if self.isLoad {
            topView.requestTVoiceTypeIconList()
        }
        super.viewWillAppear(animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        DMAudioPlayer.shared.destroyPlayer()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        
        setupData()
    }
    func setupUI() {
        
        addBgView()
        
        navigationItem.title = "tabbar_yuyin".localized
        
        view.addSubview(topView)
        topView.snp.makeConstraints { make in
            make.top.equalTo(view).offset(kNaviHeight + 6)
            make.leading.equalTo(view).offset(16)
            make.trailing.equalTo(view).offset(-16)
            make.height.equalTo(150)
        }
        
        let segmentHeight = 44.0
        
        segmentedView.dataSource = segmentedDataSource
        segmentedView.delegate = self
        self.view.addSubview(segmentedView)
        segmentedView.snp.makeConstraints { make in
            make.top.equalTo(topView.snp.bottom).offset(10)
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(segmentHeight)
        }
        
        let listH = kScreenHeight - listContainerViewY - kTabBarHeight
        listContainerView.frame = CGRect(x: 0, y: listContainerViewY, width: kScreenWidth, height: listH)
        segmentedView.listContainer = listContainerView
        self.view.addSubview(listContainerView)
    }
    
    private func setupData() {
        self.segmentedDataSource.titles = titles
        let view = getMainCollectionView(0)
        self.views.append(view)
        let view1 = getMainCollectionView(1)
        self.views.append(view1)
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now()) {
            self.segmentedView.reloadData()
            self.listContainerView.reloadData()
        }
    }
    
    private func getMainCollectionView(_ type: Int) -> DMVoiceBottomListView {
        let listH = kScreenHeight - listContainerViewY - kTabBarHeight
        let view = DMVoiceBottomListView(frame: CGRect(x: 0, y: 0, width: kScreenWidth, height: listH))
        view.type = type
        return view
    }
    
    let topView = DMVoiceTopView()
    private var segmentedDataSource: JXSegmentedTitleDataSource = {
        let dataSource = JXSegmentedTitleDataSource()
        dataSource.isTitleColorGradientEnabled = true
        dataSource.titleSelectedColor = DM5390BC
        dataSource.titleNormalColor = UIColor.black
        
        dataSource.titleNormalFont = UIFont.systemFont(ofSize: 18, weight: .medium)
        dataSource.titleSelectedFont = UIFont.boldSystemFont(ofSize: 15)
        dataSource.itemSpacing = 30
        dataSource.isItemSpacingAverageEnabled = false
        dataSource.isTitleColorGradientEnabled = true
        dataSource.isTitleZoomEnabled = true
        dataSource.titleSelectedZoomScale = 1.375
        return dataSource
    }()
    private var segmentedView: JXSegmentedView = {
        let segmentedView = JXSegmentedView()
        
        let indicator = JXSegmentedIndicatorLineView()
        indicator.indicatorHeight = 3
        indicator.indicatorColor = DM5390BC
//        indicator.verticalOffset = 8

        segmentedView.indicators = [indicator]
        return segmentedView
    }()
    private lazy var listContainerView: JXSegmentedListContainerView = {
        return JXSegmentedListContainerView(dataSource: self)
    }()
}

extension VoiceController: JXSegmentedViewDelegate {
    func segmentedView(_ segmentedView: JXSegmentedView, didSelectedItemAt index: Int) {
        if let dotDataSource = segmentedDataSource as? JXSegmentedDotDataSource {
            //先更新数据源的数据
            dotDataSource.dotStates[index] = false
            //再调用reloadItem(at: index)
            segmentedView.reloadItem(at: index)
        }
        DMAudioPlayer.shared.destroyPlayer()
    }
}

extension VoiceController: JXSegmentedListContainerViewDataSource {
    func numberOfLists(in listContainerView: JXSegmentedListContainerView) -> Int {
        if let titleDataSource = segmentedView.dataSource as? JXSegmentedBaseDataSource {
            return titleDataSource.dataSource.count
        }
        return 0
    }

    func listContainerView(_ listContainerView: JXSegmentedListContainerView, initListAt index: Int) -> JXSegmentedListContainerViewListDelegate {
        return self.views[index]
    }
}
