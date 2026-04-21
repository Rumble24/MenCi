# 首页
1.历史录音数据


录音
https://www.jianshu.com/p/64c20c5a4a73


https://www.espressif.com.cn/sites/default/files/documentation/esp32_bluetooth_networking_user_guide_cn.pdf
蓝牙配网SDK 

播放器 播放：CLPlayer-master
给蓝牙配网
给服务端配网

// com.wingtop.voice.sensor

#需求

15.翻译
18.手机号 和 邮箱验证


//1.快捷录音 历史录音 的 voiceid那里获取？
//5.修改密码
//6.查看 手册
//6.选择wifi
//7.设置设备页面获取wifi名字
//8.修改地点弹窗 地点 国内外
//2.录音页面
//3.情景页面
//4.修改模式
//5.反馈页面
//6.选择周时间 修改
//12.录音页面 接口 和 历史录音怎么整
//5.反馈页面 接口调整  
//10.首页录音页面 接口调整
//11.首页修改设备选中状态  
//14.推出登录
//13.修改模式 增加模式 接口调整 
//16.如何判断是创建
//17.周时间多选

打包错误：修改版本号为11

english
arabic
russian
korean
japanese
french 
german 德国
indonesian 印尼
spanish 西班牙语
turkish 土耳其
portuguese 葡萄牙语
thai 泰国
malay 马来语
italian 意大利
dutch 荷兰





// 切换刷新
// 点击刷新







设置 WiFi 的工作模式:  Station
bool wifi_set_opmode (uint8 opmode)
//opmode：
//0x01: Station 模式；
//0x02：SoftAP 模式；
//0x03：Station+SoftAP 模式
//返回值：true：成功；false：失败；



1.手势优先级
 collectionView?.panGestureRecognizer.require(toFail: liveCell.messageCollection.panGestureRecognizer)

2. 改变图片颜色
imageView.tintColor = color
imageView.image = UIImage(named: "live_top_like")?.withRenderingMode(.alwaysTemplate)

3.改变图片方向
* 旋转图片 api  [UIImage imageWithCGImage:backImage.CGImage scale:backImage.scale orientation:UIImageOrientationDown];


if (@available(iOS 11.0, *)) {
    self.tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
} else {
    // Fallback on earlier versions
    self.automaticallyAdjustsScrollViewInsets = NO;

}

mas_topLayoutGuide
mas_bottomLayoutGuide


UIViewContentModeScaleToFill 图片以控件大小为准  填满  （以椭圆形为例，变形）

UIViewContentModeScaleAspectFit  图片以自身宽高比为准填充 ，剩余空间透明（不变形）

UIViewContentModeScaleAspectFill  图片显示不全，类似于放大并显示一部分


DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 0.1) {
    self.createPlayer()
}


NSMutableAttributedString *mAtt = [[NSMutableAttributedString alloc] initWithString:desc];
mAtt.yy_font = [UIFont systemFontOfSize:10];
mAtt.yy_color = [UIColor whiteColor];
[mAtt yy_setColor:[UIColor SL00C584] range:[desc rangeOfString:key1]];
[mAtt yy_setColor:[UIColor SL00C584] range:[desc rangeOfString:key2]];
lab.attributedText = mAtt;

[weak contentAtt] 


nameLabel.setContentCompressionResistancePriority(.defaultLow, for: NSLayoutConstraint.Axis.horizontal)
goldLabel.setContentCompressionResistancePriority(.defaultHigh, for: NSLayoutConstraint.Axis.horizontal)

setContentCompressionResistancePriority(抗压缩)，这个值越低，就会在宽度不够的情况下，被压缩。

setContentHuggingPriority(抗拉伸)，这个值越低，就会在宽度多余的情况下，被拉伸。常见的视图默认给的值是

for (index,live) in self.collectionView.lives!.enumerated() {
    if live.extraProperties?.streamType == 1 {
        row = index
        break
    }
}


"live_request_failed" = "请求失败";

/// 字典获取安全的字符串
getSafeString

