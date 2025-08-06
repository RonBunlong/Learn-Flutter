// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'VibeBuy';

  @override
  String get login => '登录';

  @override
  String get signup => '注册';

  @override
  String get home => '首页';

  @override
  String get message => '消息';

  @override
  String get favorite => '收藏';

  @override
  String get cart => '购物车';

  @override
  String get profile => '个人资料';

  @override
  String get welcomeMessage => '欢迎来到 VibeBuy！';

  @override
  String get email => '电子邮件';

  @override
  String get password => '密码';

  @override
  String get username => '用户名';

  @override
  String get confirmPassword => '确认密码';

  @override
  String get alreadyHaveAnAccount => '已经有账户了？';

  @override
  String get dontHaveAnAccount => '没有账户？';

  @override
  String get signOut => '登出';

  @override
  String get addToCart => '加入购物车';

  @override
  String get checkout => '去结算';

  @override
  String get continueShopping => '继续购物';

  @override
  String get placeOrder => '提交订单';

  @override
  String get searchForProducts => '搜索产品...';

  @override
  String get categories => '分类';

  @override
  String get featuredProducts => '特色产品';

  @override
  String get newArrivals => '新品上市';

  @override
  String get myOrders => '我的订单';

  @override
  String get shippingAddress => '送货地址';

  @override
  String get paymentMethod => '支付方式';

  @override
  String get subtotal => '小计';

  @override
  String get total => '总计';

  @override
  String get loginSuccessful => '登录成功！';

  @override
  String get signupSuccessful => '注册成功！请登录。';

  @override
  String get genericError => '出错了，请重试。';

  @override
  String get cartIsEmpty => '您的购物车是空的。';

  @override
  String get products => '产品';

  @override
  String get details => '详情';

  @override
  String get reviews => '评价';

  @override
  String get viewAll => '查看全部';

  @override
  String get requiredField => '此项为必填项';

  @override
  String get passwordsDoNotMatch => '密码不匹配';

  @override
  String get settings => '设置';

  @override
  String get notifications => '通知';

  @override
  String get appSettings => '应用设置';

  @override
  String get language => '语言';

  @override
  String get theme => '主题';

  @override
  String get lightMode => '浅色模式';

  @override
  String get darkMode => '深色模式';

  @override
  String get systemDefault => '跟随系统';

  @override
  String get editProfile => '编辑个人资料';

  @override
  String get changePassword => '修改密码';

  @override
  String get myAddresses => '我的地址';

  @override
  String get addAddress => '添加新地址';

  @override
  String get description => '描述';

  @override
  String get specifications => '规格';

  @override
  String get size => '尺寸';

  @override
  String get color => '颜色';

  @override
  String get quantity => '数量';

  @override
  String get outOfStock => '已售罄';

  @override
  String get shippingOptions => '配送选项';

  @override
  String get orderSummary => '订单摘要';

  @override
  String get promoCode => '优惠码';

  @override
  String get apply => '应用';

  @override
  String get invalidPromoCode => '无效的优惠码';

  @override
  String get orderStatus => '订单状态';

  @override
  String get processing => '处理中';

  @override
  String get shipped => '已发货';

  @override
  String get shippingCost => '运费';

  @override
  String get delivered => '已送达';

  @override
  String get cancelled => '已取消';

  @override
  String get returned => '已退回';

  @override
  String get noMessages => '没有消息';

  @override
  String get invalidEmailFormat => '电子邮件格式无效';

  @override
  String get passwordTooShort => '密码太短（最少6个字符）';

  @override
  String get ok => '好的';

  @override
  String get all => '全部';

  @override
  String get changeTheme => '更换主题';

  @override
  String get changeThemeConfirmation => '更换主题将重新加载应用程序。要继续吗？';

  @override
  String get changeLanguage => '更换语言';

  @override
  String get changeLanguageConfirmation => '更换语言将重新加载应用程序。要继续吗？';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get edit => '编辑';

  @override
  String get delete => '删除';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get clearCart => '清空购物车';

  @override
  String get areYouSure => '您确定吗？';

  @override
  String get clear => '清除';

  @override
  String get clearCartConfirmation => '您确定要清空购物车中的所有商品吗？';

  @override
  String get deleteItemConfirmation => '您确定要删除此项目吗？';

  @override
  String get onlyThreeDaysLeft => '仅剩三天!';

  @override
  String get purchase => '购买';

  @override
  String get seeAll => '查看全部';

  @override
  String get deleteItem => '删除项目';

  @override
  String get noProductsFound => '没有找到产品';

  @override
  String get somethingWentWrong => '出了点问题';

  @override
  String get selectVariant => '请选择所有选项。';

  @override
  String itemAddedToCart(String productName) {
    return '$productName 已添加到购物车！';
  }

  @override
  String removeItemConfirmation(Object productName) {
    return '您确定要将 $productName 从购物车中移除吗？';
  }

  @override
  String deleteProductConfirmation(Object productName) {
    return '您确定要将 $productName 从购物车中移除吗？';
  }

  @override
  String get orderedInformation => '订购信息';

  @override
  String get orderId => '订单号';

  @override
  String get orderDate => '订购日期';

  @override
  String get items => '项目';

  @override
  String get orderedDetails => '订购详情';
}
