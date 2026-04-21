//
//  DMFeedBackController.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/16.
//

import UIKit
import HXPHPicker
import Alamofire

class DMFeedBackController: DMBaseController {

    let addImage = UIImage(named: "feedback_add")!
    lazy var images: [UIImage] = [addImage]
    var titleLength = 0 {
        didSet {
            self.titleCount.text = "\(titleLength)/30"
        }
    }
    var countLength = 0 {
        didSet {
            self.contentCount.text = "\(countLength)/500"
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        addBgView()
        
        title = "me_feedback".localized
        
        createSubViews()
    }

    let attrs = [
        NSAttributedString.Key.font: UIFont.systemFont(ofSize:16),
        NSAttributedString.Key.foregroundColor: UIColor(hexString: "#BDCFDB")
    ]
    
    lazy var titleView = UIView(bgColor: .white, cornerRadius: 4)
    
    lazy var titleField : UITextField = {
        let textField = UITextField()
        textField.delegate = self
        textField.textColor = DM5390BC
        textField.font = .systemFont(ofSize: 15)
        textField.attributedPlaceholder = NSAttributedString.init(string: "me_feedback_title".localized, attributes: attrs)
        textField.clearButtonMode = .never
        textField.backgroundColor = UIColor.white
        textField.layer.cornerRadius = 4
        return textField
    }()
    private lazy var titleCount: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = UIFont.systemFont(ofSize: 14)
        label.text = "0/30"
        label.textAlignment = isArabian() ? .left : .right
        return label
    }()
    
    lazy var contentView = UIView(bgColor: .white, cornerRadius: 4)
    lazy var contentTextView : DMTextView = {
        let textField = DMTextView()
        textField.delegate = self
        textField.textColor = DM5390BC
        textField.font = .systemFont(ofSize: 14)
        textField.placeHolder = "me_feedback_content".localized
        textField.placeHolderColor = UIColor(hexString: "#BDCFDB")
        textField.backgroundColor = UIColor.white
        textField.layer.cornerRadius = 4
        return textField
    }()
    private lazy var contentCount: UILabel = {
        let label = UILabel()
        label.textColor = DM5390BC
        label.font = UIFont.systemFont(ofSize: 14)
        label.text = "0/500"
        label.textAlignment = isArabian() ? .left : .right
        return label
    }()
    
    lazy var collectionView : UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 10
        layout.minimumInteritemSpacing = 10
        layout.itemSize = CGSize(width: floor((kScreenWidth - 40)/3.0), height: floor((kScreenWidth - 40)/3.0))
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.isScrollEnabled = false
        collectionView.register(DMFeedBackCell.self, forCellWithReuseIdentifier: "DMFeedBackCell")
        if #available(iOS 11.0, *) {
            collectionView.contentInsetAdjustmentBehavior = .never
        }
        return collectionView
    }()
    
    private var okBtn = UIButton(
        title: "comm_yes".localized,
        titleColor: .white,
        font: UIFont.mediumFont(ofSize: 13),
        bgColor: DM5390BC,
        cornerRadius: 24,
        target: self, action: #selector(okBtnAction)
    )
}


extension DMFeedBackController {
    @objc func okBtnAction() {
        var imgCount = images.count
        if images.contains(addImage) {
            imgCount = imgCount - 1
        }
        if titleLength == 0 && countLength == 0 && imgCount == 0 {
            IDToast.id_show(msg: "me_feedback_tip".localized)
            return
        }
        var uploadImages: [UIImage] = []
        for item in images {
            if item !== addImage {
                uploadImages.append(item)
            }
        }
        if uploadImages.count == 0 {
            self.requestFeedback(fileName: nil)
            return
        }
        
        
        let group = DispatchGroup()
        let queue = DispatchQueue(label: "1")
        
        var fileNames: [String] = []
        
        for item in uploadImages {
            group.enter()
            queue.async(group: group, execute:DispatchWorkItem {
                DMNetManager.shared.upload(images: [item], success: { dic in
                    if let model = DMUploadFileModel.deserialize(from: dic) {
                        if let fileName = model.fileName {
                            fileNames.append(fileName)
                        } else if model.msg != nil {
                            IDToast.id_show(msg: (model.msg)!)
                        }
                    }
                    group.leave()
                }, failure: { error in
                    IDToast.id_show(msg: "comm_failure".localized)
                    group.leave()
                })
            })
        }
        group.notify(queue: DispatchQueue.main) {
            self.requestFeedback(fileName: fileNames.joined(separator: ","))
        }
    }
    
    private func requestFeedback(fileName: String?) {
        var params: [String : Any] = [
            "feedbackDescribe": titleField.text ?? "",
            "feedbackDetailed": contentTextView.text ?? "",
        ]
        if let fileName = fileName {
            params["feedbackDetailedPath"] = fileName
        }
        DMNetManager.shared.post(postFeedback, params: params) { data in
            if let model = DMBaseModel.deserialize(from: data) {
                if model.success == true {
                    IDToast.id_show(msg: "comm_success".localized)
                    self.navigationController?.popViewController(animated: true)
                } else if model.msg != nil {
                    IDToast.id_show(msg: (model.msg)!)
                }
            }
        } failure: { error in
            IDToast.id_show(msg: "comm_failure".localized)
        }
    }
}


extension DMFeedBackController: UICollectionViewDelegate,UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return images.count
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMFeedBackCell", for: indexPath) as! DMFeedBackCell
        let image = images[indexPath.row]
        cell.deleteBtn.isHidden = image === addImage
        cell.imageView.image = image
        cell.deleteAction = { [weak self] in
            if self?.images.count ?? 0 == 6 && self?.images.contains(self!.addImage) == false {
                self?.images.append(self!.addImage)
            }
            self?.images.removeAll(where: { $0 === image })
            self?.collectionView.reloadData()
        }
        return cell
    }
        
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let image = images[indexPath.row]
        if image === addImage {
            presentPickerController()
        }
    }
    
    func presentPickerController() {
        let config = PickerConfiguration()
        config.maximumSelectedCount = 6 - self.images.count + 1
        config.selectOptions = [.photo]
        let pickerController = PhotoPickerController.init(picker: config)
        pickerController.pickerDelegate = self
        pickerController.isOriginal = false
        //pickerController.localAssetArray = localAssetArray
        pickerController.autoDismiss = true
        present(pickerController, animated: true, completion: nil)
    }
}

extension DMFeedBackController: PhotoPickerControllerDelegate {
    func pickerController(_ pickerController: PhotoPickerController, didFinishSelection result: PickerResult) {
        result.getImage { (image, photoAsset, index) in
        } completionHandler: { (images) in
            self.images.removeLast()
            self.images.append(contentsOf: images)
            if self.images.count < 6 {
                self.images.append(self.addImage)
            }
            self.collectionView.reloadData()
        }
    }
    
    /// 点击取消时调用
    /// - Parameter pickerController: 对应的 PhotoPickerController
    func pickerController(didCancel pickerController: PhotoPickerController) {
        
    }
}


extension DMFeedBackController: UITextFieldDelegate, UITextViewDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if (textField.text?.count ?? 0) - range.length + string.count > 30 {
            return false
        }
        self.titleLength = (textField.text?.count ?? 0) - range.length + string.count
        return true
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if (textView.text?.count ?? 0) - range.length + text.count > 500 {
            return false
        }
        self.countLength = (textView.text?.count ?? 0) - range.length + text.count
        return true
    }
}


extension DMFeedBackController {
    func createSubViews() {
        view.addSubview(titleView)
        view.addSubview(contentView)
        view.addSubview(collectionView)
        view.addSubview(okBtn)

        titleView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
            make.trailing.equalToSuperview().offset(-10)
            make.top.equalToSuperview().offset(kNaviHeight)
            make.height.equalTo(52)
        }
        contentView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
            make.trailing.equalToSuperview().offset(-10)
            make.top.equalTo(titleView.snp.bottom).offset(10)
            make.height.equalTo(130)
        }
        collectionView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
            make.trailing.equalToSuperview().offset(-10)
            make.top.equalTo(contentView.snp.bottom).offset(16)
            make.height.equalTo(floor((kScreenWidth - 40)/3.0) * 2 + 20)
        }
        okBtn.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.top.equalTo(collectionView.snp.bottom).offset(16)
            make.height.equalTo(48)
        }
        
        
        titleView.addSubview(titleField)
        titleView.addSubview(titleCount)
        titleField.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
            make.trailing.equalToSuperview().offset(-56)
            make.top.bottom.equalToSuperview()
        }
        titleCount.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-6)
            make.centerY.equalToSuperview()
        }
        
        
        contentView.addSubview(contentTextView)
        contentView.addSubview(contentCount)
        contentTextView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
            make.trailing.equalToSuperview().offset(-10)
            make.top.equalToSuperview().offset(4)
            make.bottom.equalTo(contentCount.snp.top).offset(-6)
        }
        contentCount.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-6)
            make.bottom.equalToSuperview().offset(-6)
        }
    }
    
}
