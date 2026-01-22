import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct LoginPage {
  @State isLogin: boolean = true; // 切换登录与注册模式
  @State account: string = '';
  @State password: string = '';

  build() {
    Stack() {
      // 全局背景颜色
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#F1F3F5')

      Column({ space: 20 }) {
        // 标题
        Text(this.isLogin ? '图书借阅系统' : '新用户注册')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor('#182431')
          .margin({ top: 60, bottom: 30 })

        // 账号输入框
        TextInput({ placeholder: '请输入账号', text: this.account })
          .width('85%')
          .height(55)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .padding({ left: 15 })
          .onChange(v => this.account = v)

        // 密码输入框 (新增)
        TextInput({ placeholder: '请输入密码' })
          .width('85%')
          .height(55)
          .type(InputType.Password) // 密码模式，内容不可见
          .backgroundColor(Color.White)
          .borderRadius(12)
          .padding({ left: 15 })
          .onChange(v => this.password = v)

        // 登录/注册 按钮
        Button(this.isLogin ? '进入书城' : '立即注册')
          .width('85%')
          .height(50)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .margin({ top: 20 })
          .onClick(() => this.handleAction())

        // 切换模式文本
        Text(this.isLogin ? '没有账号？点击注册' : '已有账号？返回登录')
          .fontSize(14)
          .fontColor('#007DFF')
          .onClick(() => {
            this.isLogin = !this.isLogin;
          })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }

  // 统一处理点击事件
  handleAction() {
    if (this.account.trim() === '' || this.password.trim() === '') {
      promptAction.showToast({ message: '账号或密码不能为空' });
      return;
    }

    if (this.isLogin) {
      // 登录成功跳转
      router.replaceUrl({
        url: 'pages/MainPage',
        params: { account: this.account }
      });
    } else {
      // 注册逻辑模拟
      promptAction.showToast({ message: '注册成功，请登录！' });
      this.isLogin = true;
    }
  }
}