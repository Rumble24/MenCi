//
//  DMLocationPicker.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/17.
//

import UIKit

fileprivate let pickerH: CGFloat = 216
fileprivate let btnH: CGFloat = 45

class DMLocationPicker: UIView {

    weak var popView: SLSlidePopView?

    var data: [DMAreaChildModel]? {
        didSet {
            self.pickerView.reloadAllComponents()
        }
    }
    
    var sucessReturnB: ((_ date:String) -> Void)?//选择的回调

    var selected0 = 0
    var selected1 = 0
    var selected2 = 0
    
    fileprivate var returnString:String  {
        get {
            guard let data = data else {
                return ""
            }
            let shengArr = data[selected0]
            let shiArr = shengArr.children?[selected1]
            let quArr = shiArr?.children?[selected2]
            
            let sheng = shengArr.label ?? ""
            let shi = shiArr?.label ?? ""
            let qu = quArr?.label ?? ""
            
            return "\(sheng),\(shi),\(qu)"
        }
    }
    
    static func showDMLocationPickerView() -> DMLocationPicker {
        let h = pickerH + btnH + kAdaptTabHeight
        let content = DMLocationPicker.init(frame: CGRect(x: 0, y: kScreenHeight - h, width: kScreenWidth, height: h))
        let popView = SLSlidePopView.init(frame: kScreenBounds, contentView: content)
        popView.contentDragDismissEnable = false
        popView.hasMaskBackgroundColor = true
        popView.showFrom(fromView: getRootControllerView(), completion: nil)
        content.popView = popView
        return content
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        backgroundColor = .white
        layer.mask = CALayer.dm_clipCornerLayer(corner: [.topLeft,.topRight], cornerRadius: kPopViewRadius, frame: self.bounds)

        //addSubview(topLine)

        backgroundColor = UIColor.white
        
        self.cancelButton.setTitleColor(UIColor.gray, for: .normal)
        self.cancelButton.tag = 101
        self.cancelButton.addTarget(self, action: #selector(buttonClick(_:)), for: .touchUpInside)
        
        self.confirmButton.setTitleColor(UIColor.gray, for: .normal)
        self.confirmButton.tag = 102
        self.confirmButton.addTarget(self, action: #selector(buttonClick(_:)), for: .touchUpInside)
        
        self.pickerView.dataSource = self
        self.pickerView.delegate = self
        
        self.addSubview(cancelButton)
        self.addSubview(confirmButton)
        self.addSubview(pickerView)
        
        self.cancelButton.snp.makeConstraints { (make) in
            make.top.equalToSuperview()
            make.leading.equalTo(self.snp.leading)
            make.size.equalTo(CGSize(width: 90, height: btnH))
        }

        self.confirmButton.snp.makeConstraints { (make) in
            make.top.equalToSuperview()
            make.trailing.equalTo(self.snp.trailing)
            make.height.equalTo(btnH)
            make.width.equalTo(90)
        }
        
        pickerView.snp.makeConstraints { (make) in
            make.top.equalTo(self.confirmButton.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(-kAdaptTabHeight)
        }
        
        // 默认选中第0个
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    lazy var topLine = UIView(bgColor: UIColor(hexString: "#5390BC", alpha: 0.3), cornerRadius: 2.5)

    fileprivate lazy var cancelButton:UIButton = {
        let cancelButton = UIButton()
        cancelButton.setTitle("取消", for: .normal)
        cancelButton.titleLabel?.textColor = DM5390BC
        cancelButton.titleLabel?.font = UIFont.systemFont(ofSize: CGFloat(14))
        return cancelButton
    }()
    
    fileprivate lazy var confirmButton:UIButton = {
        let confirmButton = UIButton()
        confirmButton.setTitle("确定", for: .normal)
        confirmButton.titleLabel?.textColor = DM5390BC
        confirmButton.titleLabel?.font = UIFont.systemFont(ofSize: CGFloat(14))
        return confirmButton
    }()
        
    fileprivate var pickerView = UIPickerView()
    
}

extension DMLocationPicker:UIPickerViewDelegate,UIPickerViewDataSource {
    
    //返回UIPickerView当前的列数
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        if self.data?.count ?? 0 == 0 {
            return 0
        }
        return 3
    }
    
    //确定每一列返回的东西
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        guard let data = self.data else {
            return 0
        }
        switch component {
        case 0:
            return data.count
        case 1:
            return data[self.selected0].children?.count ?? 0
        case 2:
            return data[self.selected0].children?[self.selected1].children?.count ?? 0
        default:
            return 0
        }
    }
    
    //返回一个视图，用来设置pickerView的每行显示的内容。
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        let label  = UILabel(frame: CGRect(x: kScreenWidth * CGFloat(component) / 3 , y: 0, width: kScreenWidth/3, height: 30))
        label.font = UIFont.systemFont(ofSize: CGFloat(14))
        label.textColor = DM5390BC
        label.textAlignment = .center
        guard let data = self.data else {
            return label
        }
        switch component {
        case 0:
            label.text = data[row].label;
        case 1:
            let child = data[self.selected0].children
            label.text = child?[row].label
        case 2:
            let child = data[self.selected0].children?[self.selected1].children
            label.text = child?[row].label
        default:
            break
        }
        
        return label
    }
    
    //当点击UIPickerView的某一列中某一行的时候，就会调用这个方法
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        switch component {
        case 0:
            self.selected0 = row
            self.pickerView.reloadComponent(1)
            self.pickerView.reloadComponent(2)
        case 1:
            self.selected1 = row
            self.pickerView.reloadComponent(2)
        case 2:
            self.selected2 = row
        default:
            break
        }
    }
}


extension DMLocationPicker {
    //MARK:按钮的点击
    @objc
    fileprivate func buttonClick(_ sender:UIButton) {
        switch sender.tag {
        case 101:
            self.dismiss()
        case 102:
            if self.sucessReturnB != nil {
                self.sucessReturnB!(returnString)
                self.dismiss()
            }
        default:
            break
        }
    }
    func dismiss() {
        self.popView?.dismiss()
    }
}
