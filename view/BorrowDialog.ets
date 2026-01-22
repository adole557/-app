@CustomDialog
export struct BorrowDialog {
  controller: CustomDialogController
  bookTitle: string = ''
  // 回调函数：把选择的天数传给主页面
  onConfirm: (days: number) => void = () => {}

  build() {
    Column({ space: 20 }) {
      Text('确认借阅').fontSize(20).fontWeight(FontWeight.Bold)
      Text(`书籍：《${this.bookTitle}》`).fontSize(16)
      Text('请选择借阅时长：').fontSize(14).fontColor('#666')

      Row({ space: 15 }) {
        Button('7 天').onClick(() => {
          this.onConfirm(7);
          this.controller.close();
        }).width('40%')

        Button('14 天').onClick(() => {
          this.onConfirm(14);
          this.controller.close();
        }).width('40%')
      }.width('100%').justifyContent(FlexAlign.Center)

      Text('取消').fontColor(Color.Gray).onClick(() => {
        this.controller.close();
      })
    }
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .width('80%')
  }
}