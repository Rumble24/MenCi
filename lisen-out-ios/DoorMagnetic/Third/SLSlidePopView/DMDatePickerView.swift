//
//  DMDatePickerView.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/16.
//

import UIKit

fileprivate let kSCREEN_WIDTH = UIScreen.main.bounds.size.width


fileprivate let mycommonEdge:CGFloat = 13//lable上下左右编剧
//常用字体大小
fileprivate let mylableSize = 15//设置常用字体大小为16

fileprivate let pickerH: CGFloat = 216
fileprivate let btnH: CGFloat = 45

enum DatePickerStyle {
    case KDatePickerWeekDay    //周
    case KDatePickerHourAndMin    //时分
    case KDatePickerDate    //年月日
    case KDatePickerTime    //年月日时分
    case KDatePickerSecond  //年月日时分秒
}

class DMDatePickerView: UIView {
    
    weak var popView: SLSlidePopView?

    var canButtonReturnB: (() -> Void)? //取消按钮的回调
    
    var sucessReturnB: ((_ date:String) -> Void)?//选择的回调
    
    fileprivate var datePickerStyle:DatePickerStyle!
    
    fileprivate var unitFlags:Set<Calendar.Component>!
    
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
        
    fileprivate var returnString:String  {
        get{
            let selectedMonthFormat = String(format:"%.2d",selectedMonth)
            
            let selectedDayFormat = String(format:"%.2d",selectedDay)
            
            let selectedHourFormat = String(format:"%.2d",selectedHour)
            
            let selectedMinuteFormat = String(format:"%.2d",selectedMinute)
            
            let selectedSecondFormat = String(format:"%.2d",selectedSecond)
            
            // 2022-12-05 12:50:35
            switch datePickerStyle {
            case .KDatePickerWeekDay:
                let week = selectedWeekDay == 0 ? 7 : selectedWeekDay
                return "\(week)"
            case .KDatePickerHourAndMin:
                return "\(selectedHourFormat):\(selectedMinuteFormat)"
            case .KDatePickerDate:
                return "\(selectedYear)-\(selectedMonthFormat)-\(selectedDayFormat)"
            case .KDatePickerTime:
                return "\(selectedYear)-\(selectedMonthFormat)-\(selectedDayFormat) \(selectedHourFormat):\(selectedMinuteFormat)"
            case .KDatePickerSecond:
                return "\(selectedYear)-\(selectedMonthFormat)-\(selectedDayFormat) \(selectedHourFormat):\(selectedMinuteFormat):\(selectedSecondFormat)"
            default:
                return "\(selectedYear)-\(selectedMonthFormat)-\(selectedDayFormat) \(selectedHourFormat):\(selectedMinuteFormat)"
            }
        }
    }
    
    //数据相关
    fileprivate var yearRange = 30 + 100//年的范围
    
    fileprivate var dayRange = 0 //
    
    fileprivate var startYear = 0
    
    fileprivate var selectedYear = 0;
    fileprivate var selectedMonth = 0;
    fileprivate var selectedDay = 0;
    fileprivate var selectedHour = 0;
    fileprivate var selectedMinute = 0;
    fileprivate var selectedSecond = 0;
    
    fileprivate var selectedWeekDay = 0;
    
    fileprivate var selectRow: String?
    
    static func showDatePickerView(type: DatePickerStyle, selectRow: String?) -> DMDatePickerView {
        let h = btnH + pickerH + kAdaptTabHeight
        let frame = CGRect(x: 0, y: kScreenHeight - h, width: kScreenWidth, height: h)
        let content = DMDatePickerView.init(frame: frame, type: type, selectRow: selectRow)
        let popView = SLSlidePopView.init(frame: kScreenBounds, contentView: content)
        popView.contentDragDismissEnable = false
        popView.hasMaskBackgroundColor = true
        popView.showFrom(fromView: getRootControllerView(), completion: nil)
        content.popView = popView
        return content
    }
    
    func dismiss() {
        self.popView?.dismiss()
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        
        self.setUpViews()
    }
    
    convenience init(frame: CGRect, type: DatePickerStyle, selectRow: String?) {
        self.init(frame: frame)
        self.selectRow = selectRow
        self.setUpViews()
        self.initDatePickerWithType(type: type)
    }
    
    convenience init() {
        self.init(frame: .zero, type: .KDatePickerDate, selectRow: nil)
    }
    
    fileprivate func setUpViews() {
        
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
    }
    

    
    //MARK:按钮的点击
    @objc
    fileprivate func buttonClick(_ sender:UIButton) {
//        debugPrint("======取消按钮被点击=====")
        
        switch sender.tag {
        case 101:
            //取消
            self.dismiss()
        case 102:
            //确定
            if self.sucessReturnB != nil {
                
                self.sucessReturnB!(self.returnString)
                self.dismiss()
            }
        default:
            break
        }
    }
    
    
    //MARK:计算每个月有多少天
    
    fileprivate func isAllDay(year:Int, month:Int) -> Int {
        
        var   day:Int = 0
        switch(month)
        {
        case 1,3,5,7,8,10,12:
            day = 31
        case 4,6,9,11:
            day = 30
        case 2:
            
            if(((year%4==0)&&(year%100==0))||(year%400==0))
            {
                day=29
            }
            else
            {
                day=28;
            }
            
        default:
            break;
        }
        return day;
    }
}


//MARK:初始化数据
extension DMDatePickerView {
    
    fileprivate func initDatePickerWithType(type: DatePickerStyle)  {
        
        datePickerStyle = type
        let calendar0 = Calendar.init(identifier: .gregorian)//公历
        
        var comps = DateComponents()//一个封装了具体年月日、时秒分、周、季度等的类
        
        switch datePickerStyle {
        case .KDatePickerWeekDay:
            unitFlags = [.weekday]
            break
        case .KDatePickerHourAndMin:
            unitFlags = [.hour, .minute]
            break
        case .KDatePickerDate:
            unitFlags = [.year , .month , .day ]
            break
        case .KDatePickerTime:
            unitFlags = [.year , .month , .day , .hour , .minute ]
        case .KDatePickerSecond:
            unitFlags = [.year , .month , .day , .hour , .minute , .second]
        default:
            break
        }
        if let selectRow = selectRow, let date = Date.fromFormatString(dateString: selectRow) {
            comps = calendar0.dateComponents(unitFlags, from: date)
        } else {
            comps = calendar0.dateComponents(unitFlags, from: Date())
        }
        
        startYear = (comps.year ?? 100 ) - 100
        
        dayRange = self.isAllDay(year: startYear, month: 1)
        
        yearRange = 30 + 100;
        selectedYear = comps.year ?? 0;
        selectedMonth = comps.month ?? 0;
        selectedDay = comps.day ?? 0;
        
        selectedHour = comps.hour ?? 0;
        selectedMinute = comps.minute ?? 0;
        selectedSecond = comps.second ?? 0;
        
        selectedWeekDay = 0
        
        switch  datePickerStyle{
        case .KDatePickerWeekDay:
            self.pickerView.selectRow(0, inComponent: 0, animated: true)
            break
        case .KDatePickerHourAndMin:
            self.setHourAndMinSelected()
            self.pickerView.selectRow(selectedHour, inComponent: 0, animated: true)
            self.pickerView.selectRow(selectedMinute, inComponent: 1, animated: true)
            break
        case .KDatePickerDate:
            self.pickerView.selectRow(selectedYear - startYear, inComponent: 0, animated: true)
            self.pickerView.selectRow(selectedMonth - 1, inComponent: 1, animated: true)
            self.pickerView.selectRow(selectedDay - 1, inComponent: 2, animated: true)
            break
        case .KDatePickerTime:
            self.pickerView.selectRow(selectedYear - startYear, inComponent: 0, animated: true)
            self.pickerView.selectRow(selectedMonth - 1, inComponent: 1, animated: true)
            self.pickerView.selectRow(selectedDay - 1, inComponent: 2, animated: true)
            self.pickerView.selectRow(selectedHour , inComponent: 3, animated: true)
            self.pickerView.selectRow(selectedMinute , inComponent: 4, animated: true)
        case .KDatePickerSecond:
            self.pickerView.selectRow(selectedYear - startYear, inComponent: 0, animated: true)
            self.pickerView.selectRow(selectedMonth - 1, inComponent: 1, animated: true)
            self.pickerView.selectRow(selectedDay - 1, inComponent: 2, animated: true)
            self.pickerView.selectRow(selectedHour , inComponent: 3, animated: true)
            self.pickerView.selectRow(selectedMinute , inComponent: 4, animated: true)
            self.pickerView.selectRow(selectedSecond, inComponent: 5, animated: true)
        default:
            break
        }
        self.pickerView.reloadAllComponents()
    }
    
    
    
    private func setHourAndMinSelected() {
        if let selectRow = selectRow {
            let timeArr = selectRow.components(separatedBy: ":")
            if timeArr.count == 2 {
                var index0 = (Int(timeArr[0]) ?? 0)
                var index1 = (Int(timeArr[1]) ?? 0)
                if index0 > 23 || index0 < 0 { index0 = 0 }
                if index1 > 59 || index1 < 0 { index1 = 0 }
                selectedHour = index0;
                selectedMinute = index1;
            } else {
                selectedHour = 0;
                selectedMinute = 0;
            }
        } else {
            selectedHour = 0;
            selectedMinute = 0;
        }
    }
    
    private func setSecondSelected() {

    }
}

//MARK:UIPickerViewDataSource, UIPickerViewDelegate

extension  DMDatePickerView:UIPickerViewDelegate,UIPickerViewDataSource{
    
    //返回UIPickerView当前的列数
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return unitFlags == nil ? 0 : unitFlags.count
    }
    
    //确定每一列返回的东西
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        
        switch component {
        case 0:
            if self.datePickerStyle == .KDatePickerWeekDay {
                return 7
            }
            else if self.datePickerStyle == .KDatePickerHourAndMin {
                return 24
            }
            return yearRange
        case 1:
            if self.datePickerStyle == .KDatePickerHourAndMin {
                return 60
            }
            return 12
        case 2:
            return dayRange
        case 3:
            return 24
        case 4:
            return 60
        case 5:
            return 60
        default:
            return 0
        }
    }
    
    //返回一个视图，用来设置pickerView的每行显示的内容。
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        
        
        let label  = UILabel(frame: CGRect(x: kSCREEN_WIDTH * CGFloat(component) / 6 , y: 0, width: kSCREEN_WIDTH/6, height: 30))
        
        label.font = UIFont.systemFont(ofSize: CGFloat(14), weight: .medium)
        label.textColor = DM5390BC
        
        label.tag = component*100+row
        
        label.textAlignment = .center
        
        switch component {
        case 0:
            if self.datePickerStyle == .KDatePickerWeekDay {
                label.text = getWeekDay(row: row)
            }
            else if self.datePickerStyle == .KDatePickerHourAndMin {
                label.text = String(format:"%.2d", row);
            }
            else {
                label.frame = CGRect(x:5, y:0,width:kSCREEN_WIDTH/4.0, height:30);
                label.text = "\(self.startYear + row)";
            }
        case 1:
            if self.datePickerStyle == .KDatePickerHourAndMin {
                label.text = String(format:"%.2d", row);
            }
            else {
                label.frame=CGRect(x:kSCREEN_WIDTH/4.0, y:0,width:kSCREEN_WIDTH/8.0, height:30);
                label.text="\(row + 1)";
            }
        case 2:
            
            label.frame=CGRect(x:kSCREEN_WIDTH*3/8, y:0,width:kSCREEN_WIDTH/8.0, height:30);
            
            
            label.text="\(row + 1)";
        case 3:
            
            label.textAlignment = .right
            
            label.text="\(row )";
        case 4:
            
            label.textAlignment = .right
            
            label.text="\(row )";
        case 5:
            
            label.textAlignment = .right
            
            label.frame=CGRect(x:kSCREEN_WIDTH/6, y:0,width:kSCREEN_WIDTH/6.0 - 5, height:30);
            
            
            label.text="\(row )";
            
        default:
            label.text="\(row )";
        }
        
        return label
    }
    
    func getWeekDay(row: Int) -> String {
        if row == 0 { return "星期日" }
        if row == 1 { return "星期一" }
        if row == 2 { return "星期二" }
        if row == 3 { return "星期三" }
        if row == 4 { return "星期四" }
        if row == 5 { return "星期五" }
        return "星期六"
    }
    
    //当点击UIPickerView的某一列中某一行的时候，就会调用这个方法
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        switch component {
        case 0:
            if self.datePickerStyle == .KDatePickerWeekDay {
                selectedWeekDay = row
            }
            else if self.datePickerStyle == .KDatePickerHourAndMin {
                selectedHour = row
            }
            else {
                self.selectedYear = self.startYear + row
                self.dayRange = self.isAllDay(year: self.startYear, month: self.selectedMonth)
                self.pickerView.reloadComponent(2)
            }
        case 1:
            if self.datePickerStyle == .KDatePickerHourAndMin {
                selectedMinute = row
            }
            else {
                self.selectedMonth =  row + 1
                self.dayRange = self.isAllDay(year: self.startYear, month: self.selectedMonth)
                self.pickerView.reloadComponent(2)
            }
        case 2:
            selectedDay = row + 1
        case 3:
            selectedHour = row
        case 4:
            selectedMinute = row
        case 5:
            selectedSecond = row
        default:
            selectedSecond = row
        }
    }
}

