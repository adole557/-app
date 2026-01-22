import router from '@ohos.router';
import { Book } from '../model/BookModel';
import { DataFactory } from '../model/DataFactory';
interface BorrowStatus {
  days: number;
  isOverdue: boolean;
}

// ==================== 弹窗组件：选择借阅天数 ====================
@CustomDialog
struct BorrowSelectDialog {
  controller: CustomDialogController
  bookTitle: string = ''
  onConfirm: (days: number) => void = () => {}

  build() {
    Column({ space: 20 }) {
      Text(`借阅书籍`)
        .fontSize(16).fontColor('#666').margin({ top: 10 })
      Text(this.bookTitle)
        .fontSize(22).fontWeight(FontWeight.Bold).textAlign(TextAlign.Center)

      Divider().color('#F0F0F0')

      Text('请选择借阅时长').fontSize(14).fontColor('#999')

      Row({ space: 15 }) {
        Button('7 天')
          .onClick(() => { this.onConfirm(7); this.controller.close() })
          .layoutWeight(1).height(45).backgroundColor('#007DFF')

        Button('14 天')
          .onClick(() => { this.onConfirm(14); this.controller.close() })
          .layoutWeight(1).height(45).backgroundColor('#007DFF')
      }
      .width('100%')

      Text('取消')
        .fontColor(Color.Gray)
        .padding(10)
        .onClick(() => this.controller.close())
    }
    .padding(25)
    .backgroundColor(Color.White)
    .borderRadius(20)
  }
}

@Entry
@Component
struct MainPage {
  @State historyBooks: Book[] = [];
  @State modernBooks: Book[] = [];
  @State account: string = '';
  @State currentDate: Date = new Date(2026, 5, 1); // 默认6月1日
  @State selectedBook: Book | null = null;
  @State refreshTrigger: number = 0; // 只要它变，UI 必须重算
  // 1. 定义弹窗控制器
  dialogController: CustomDialogController = new CustomDialogController({
    builder: BorrowSelectDialog({
      bookTitle: this.selectedBook?.title || '',
      onConfirm: (days: number) : void=> this.handleBorrowConfirm(days)
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  })

  aboutToAppear() {
    this.historyBooks = DataFactory.getHistoryBooks();
    this.modernBooks = DataFactory.getModernBooks();
    const params = router.getParams() as Record<string, string>;
    this.account = (params && params.account) ? params.account : '访客用户';
  }

  // 2. 核心逻辑：借阅确认
  handleBorrowConfirm(days: number) :void{
    if (this.selectedBook) {
      this.selectedBook.isBorrowed = true;
      // 记录借书时的系统毫秒数
      this.selectedBook.borrowTimestamp = this.currentDate.getTime();
      this.selectedBook.durationDays = days;
      this.forceRefresh();
    }
  }

  // 3. 核心逻辑：计算剩余/逾期状态
  // 修改后的 getBorrowStatus 函数
  getBorrowStatus(book: Book): BorrowStatus {
    if (!book.borrowTimestamp || !book.durationDays) {
      return { days: 0, isOverdue: false } as BorrowStatus;
    }

    // 1. 获取借书当天的凌晨时间（固定不变）
    let borrowDate = new Date(book.borrowTimestamp);
    borrowDate.setHours(0, 0, 0, 0);

    // 2. 获取当前模拟系统的凌晨时间（随点击变化）
    let now = new Date(this.currentDate.getTime());
    now.setHours(0, 0, 0, 0);

    // 3. 计算相差的毫秒数并转为天数
    // getTime() 得到的是数字，直接相减
    const diffInMs = now.getTime() - borrowDate.getTime();
    const elapsedDays = Math.floor(diffInMs / (1000 * 60 * 60 * 24));

    // 4. 计算剩余天数
    const remaining = book.durationDays - elapsedDays;

    return {
      days: Math.abs(remaining), // 取绝对值用于显示数字
      isOverdue: remaining < 0    // 小于0则标记为逾期
    } as BorrowStatus;
  }

  forceRefresh() {
    this.historyBooks = [...this.historyBooks];
    this.modernBooks = [...this.modernBooks];
  }

  build() {
    Column() {
      // 时间顶栏
      Row() {
        Column() {
          Text('系统模拟日期').fontSize(12).fontColor('#999')
          Text(`${this.currentDate.getMonth() + 1}月${this.currentDate.getDate()}日`)
            .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#007DFF')
        }.alignItems(HorizontalAlign.Start)

        Button('进入下一天')
          .onClick((): void => {
            // 1. 日期逻辑
            let nextDay = new Date(this.currentDate.getTime());
            nextDay.setDate(this.currentDate.getDate() + 1);
            this.currentDate = nextDay;

            // 2. 关键：强制刷新数组引用 (这是让 ForEach 感知变化最快的方法)
            this.historyBooks = [...this.historyBooks];
            this.modernBooks = [...this.modernBooks];

            // 3. 改变触发器
            this.refreshTrigger++;
          })
      }
      .width('100%').padding(15).backgroundColor(Color.White)
      .border({ width: { bottom: 1 }, color: '#EEE' })

      Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          BookStoreView({
            history: $historyBooks,
            modern: $modernBooks,
            onBorrowClick: (book: Book) => {
              this.selectedBook = book;
              this.dialogController.open();
            }
          })
        }.tabBar('书城')

        TabContent() {
          FavoriteView({ history: $historyBooks, modern: $modernBooks })
        }.tabBar('收藏')

        TabContent() {
          UserCenterView({
            history: $historyBooks,
            modern: $modernBooks,
            // --- 关键：使用 $ 符号进行双向绑定 ---
            currentDate: $currentDate,
            account: this.account,
            statusCalc: (b: Book): BorrowStatus => this.getBorrowStatus(b)
          })
        }.tabBar('个人中心')
      }
      .layoutWeight(1)
    }
    .width('100%').height('100%').backgroundColor('#F1F3F5')
  }
}

// ==================== 子组件 1：书城 ====================
@Component
struct BookStoreView {
  @Link history: Book[];
  @Link modern: Book[];
  @State selectedType: number = 0;
  onBorrowClick: (book: Book) => void = () => {}

  build() {
    Column() {
      Row() {
        Text('历史经典').onClick(() => this.selectedType = 0)
          .fontColor(this.selectedType == 0 ? '#007DFF' : '#666').fontWeight(this.selectedType == 0 ? 700 : 400)
        Text('现代文学').onClick(() => this.selectedType = 1)
          .fontColor(this.selectedType == 1 ? '#007DFF' : '#666').fontWeight(this.selectedType == 1 ? 700 : 400)
      }.width('100%').justifyContent(FlexAlign.SpaceAround).padding(15).backgroundColor(Color.White)

      List() {
        ForEach(this.selectedType == 0 ? this.history : this.modern, (item: Book) => {
          ListItem() {
            Row() {
              Text(item.title).fontSize(18).fontColor(item.isBorrowed ? '#CCC' : '#333')
              if (!item.isBorrowed) {
                Button('借阅').height(30).fontSize(12).onClick(() => this.onBorrowClick(item))
              } else {
                Text('已借出').fontSize(14).fontColor('#CCC')
              }
            }.width('100%').justifyContent(FlexAlign.SpaceBetween).padding(15)
          }
        }, (item: Book) => item.id + item.isBorrowed)
      }.layoutWeight(1)
    }
  }
}

// ==================== 子组件 2：收藏 (省略部分代码，逻辑同前) ====================
@Component
struct FavoriteView {
  @Link history: Book[]; @Link modern: Book[];
  build() {
    Column() {
      Text('收藏夹').fontSize(24).fontWeight(FontWeight.Bold).padding(20)

      List() {
        ForEach([...this.history, ...this.modern].filter(b => b.isFavorite), (item: Book) => {
          ListItem() {
            Row() {
              Text(item.title).fontSize(18)
              Button('取消收藏').height(30).backgroundColor(Color.Gray)
                .onClick(() => {
                  item.isFavorite = false;
                  this.history = [...this.history];
                  this.modern = [...this.modern];
                })
            }
            .width('100%').justifyContent(FlexAlign.SpaceBetween).padding(15)
          }
        }, (item: Book) => item.id + item.isFavorite)
      }.layoutWeight(1)
    }
  }
}

// ==================== 子组件 3：个人中心 (分类计数关键) ====================
// ==================== 子组件 3：个人中心 (强制重绘版) ====================
@Component
struct UserCenterView {
  @Link history: Book[];
  @Link modern: Book[];
  @Link currentDate: Date; // 保持 Link 同步

  account: string = '';
  // 显式声明计算函数
  statusCalc: (b: Book) => BorrowStatus = (b: Book): BorrowStatus => {
    return { days: 0, isOverdue: false };
  }

  build() {
    Column() {
      Text(`用户: ${this.account}`).padding(20).alignSelf(ItemAlign.Start)

      List() {
        // --- 部分 1：正在借阅中 ---
        ListItemGroup({ header: this.itemHead('正在借阅中') }) {
          ForEach(
            [...this.history, ...this.modern].filter((b: Book): boolean => b.isBorrowed && !this.statusCalc(b).isOverdue),
            (item: Book): void => {
              this.BorrowedRow(item, false)
            },
            // 【最关键修改】：Key 后面加上时间戳，强制日期变化时销毁并重建列表项
            (item: Book): string => item.id + item.isBorrowed + this.currentDate.getTime().toString()
          )
        }

        // --- 部分 2：需要归还 ---
        ListItemGroup({ header: this.itemHead('需要归还 (已期满)') }) {
          ForEach(
            [...this.history, ...this.modern].filter((b: Book): boolean => b.isBorrowed && this.statusCalc(b).isOverdue),
            (item: Book): void => {
              this.BorrowedRow(item, true)
            },
            // 【最关键修改】：同上
            (item: Book): string => item.id + item.isBorrowed + this.currentDate.getTime().toString()
          )
        }
      }.layoutWeight(1).padding(10)
    }
  }

  @Builder itemHead(title: string) {
    Text(title).fontSize(14).padding(10).backgroundColor('#EEE').width('100%')
  }

  @Builder BorrowedRow(item: Book, isOverdue: boolean) {
    ListItem() {
      Row() {
        Text(item.title).fontSize(16)
        // 这里的计算会因为 ForEach 的重建而重新触发
        Text(isOverdue ? `已超出 ${this.statusCalc(item).days} 天` : `还剩 ${this.statusCalc(item).days} 天`)
          .fontColor(isOverdue ? Color.Red : Color.Green).fontSize(14)
      }
      .width('100%').justifyContent(FlexAlign.SpaceBetween).padding(15)
      .backgroundColor(Color.White).margin({ bottom: 5 }).borderRadius(10)
    }
  }
}