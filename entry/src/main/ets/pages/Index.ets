@Entry
@Component
struct Index {
  @State display: string = '0';
  @State formula: string = 'Ready';
  @State history: string = 'No calculation yet';
  @State errorText: string = '';
  @State storedValue: string = '';
  @State pendingOperator: string = '';

  private resetAll(): void {
    this.display = '0';
    this.formula = 'Ready';
    this.history = 'No calculation yet';
    this.errorText = '';
    this.storedValue = '';
    this.pendingOperator = '';
  }

  private onButton(label: string): void {
    if ('0123456789'.indexOf(label) >= 0) {
      this.inputDigit(label);
      return;
    }

    if (label === '.') {
      this.inputDot();
    } else if (label === 'C') {
      this.resetAll();
    } else if (label === 'DEL') {
      this.deleteLast();
    } else if (label === '+/-') {
      this.toggleSign();
    } else if (label === '%') {
      this.applyPercent();
    } else if (label === '=') {
      this.calculate();
    } else {
      this.chooseOperator(label);
    }
  }

  private inputDigit(digit: string): void {
    if (this.errorText.length > 0 || this.display === '0') {
      this.display = digit;
    } else {
      this.display += digit;
    }
    this.errorText = '';
  }

  private inputDot(): void {
    if (this.errorText.length > 0) {
      this.display = '0.';
      this.errorText = '';
      return;
    }
    if (this.display.indexOf('.') < 0) {
      this.display += '.';
    }
  }

  private deleteLast(): void {
    if (this.errorText.length > 0 || this.display.length <= 1) {
      this.display = '0';
      this.errorText = '';
      return;
    }
    this.display = this.display.substring(0, this.display.length - 1);
  }

  private toggleSign(): void {
    if (this.display === '0') {
      return;
    }
    this.display = this.display.startsWith('-') ? this.display.substring(1) : '-' + this.display;
  }

  private applyPercent(): void {
    const value = Number(this.display) / 100;
    this.display = this.formatNumber(value);
  }

  private chooseOperator(operator: string): void {
    if (this.pendingOperator.length > 0 && this.storedValue.length > 0) {
      if (!this.evaluatePending()) {
        return;
      }
    }

    this.storedValue = this.display;
    this.pendingOperator = operator;
    this.formula = `${this.display} ${operator}`;
    this.display = '0';
    this.errorText = '';
  }

  private calculate(): void {
    if (this.pendingOperator.length === 0 || this.storedValue.length === 0) {
      this.formula = this.display;
      return;
    }
    this.evaluatePending();
  }

  private evaluatePending(): boolean {
    const left = Number(this.storedValue);
    const right = Number(this.display);
    const operator = this.pendingOperator;

    try {
      const value = this.applyOperator(left, right, operator);
      const result = this.formatNumber(value);
      this.formula = `${this.formatNumber(left)} ${operator} ${this.formatNumber(right)} =`;
      this.history = `${this.formula} ${result}`;
      this.display = result;
      this.storedValue = '';
      this.pendingOperator = '';
      this.errorText = '';
      return true;
    } catch (error) {
      this.setError(error instanceof Error ? error.message : 'Unable to calculate.');
      return false;
    }
  }

  private applyOperator(left: number, right: number, operator: string): number {
    if (operator === '+') {
      return left + right;
    }
    if (operator === '-') {
      return left - right;
    }
    if (operator === '*') {
      return left * right;
    }
    if (right === 0) {
      throw new Error('Cannot divide by zero.');
    }
    return left / right;
  }

  private setError(message: string): void {
    this.display = '0';
    this.formula = 'Error';
    this.history = message;
    this.errorText = message;
    this.storedValue = '';
    this.pendingOperator = '';
  }

  private formatNumber(value: number): string {
    if (Number.isInteger(value)) {
      return value.toString();
    }
    return Number(value.toFixed(8)).toString();
  }

  private buttonColor(kind: string): string {
    if (kind === 'operator') {
      return '#EF8354';
    }
    if (kind === 'danger') {
      return '#D1495B';
    }
    if (kind === 'equals') {
      return '#2D6A4F';
    }
    return '#E6EEF6';
  }

  private textColor(kind: string): ResourceColor {
    return kind === 'number' ? '#102A43' : Color.White;
  }

  @Builder
  CalcButton(label: string, kind: string) {
    Button(label)
      .height(56)
      .layoutWeight(label === '0' ? 2 : 1)
      .fontSize(label.length > 2 ? 16 : 20)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.textColor(kind))
      .backgroundColor(this.buttonColor(kind))
      .borderRadius(18)
      .onClick(() => {
        this.onButton(label);
      })
  }

  build() {
    Column({ space: 20 }) {
      Column({ space: 8 }) {
        Text('Simple Calculator')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor('#102A43')
        Text('Lab2 HarmonyOS ArkTS calculator')
          .fontSize(15)
          .fontColor('#627D98')
      }
      .width('100%')
      .margin({ top: 24 })

      Column({ space: 8 }) {
        Text(this.formula)
          .fontSize(16)
          .fontColor('#829AB1')
          .width('100%')
          .textAlign(TextAlign.End)

        Text(this.display)
          .fontSize(44)
          .fontWeight(FontWeight.Bold)
          .fontColor('#102A43')
          .width('100%')
          .textAlign(TextAlign.End)
          .maxLines(1)

        Text(this.errorText.length > 0 ? this.errorText : this.history)
          .fontSize(14)
          .fontColor(this.errorText.length > 0 ? '#B42318' : '#486581')
          .width('100%')
          .textAlign(TextAlign.End)
      }
      .width('100%')
      .padding(20)
      .backgroundColor(Color.White)
      .borderRadius(24)
      .shadow({ radius: 16, color: '#18000000', offsetX: 0, offsetY: 8 })

      Column({ space: 10 }) {
        Row({ space: 10 }) {
          this.CalcButton('C', 'danger')
          this.CalcButton('DEL', 'danger')
          this.CalcButton('%', 'operator')
          this.CalcButton('/', 'operator')
        }

        Row({ space: 10 }) {
          this.CalcButton('7', 'number')
          this.CalcButton('8', 'number')
          this.CalcButton('9', 'number')
          this.CalcButton('*', 'operator')
        }

        Row({ space: 10 }) {
          this.CalcButton('4', 'number')
          this.CalcButton('5', 'number')
          this.CalcButton('6', 'number')
          this.CalcButton('-', 'operator')
        }

        Row({ space: 10 }) {
          this.CalcButton('1', 'number')
          this.CalcButton('2', 'number')
          this.CalcButton('3', 'number')
          this.CalcButton('+', 'operator')
        }

        Row({ space: 10 }) {
          this.CalcButton('+/-', 'number')
          this.CalcButton('0', 'number')
          this.CalcButton('.', 'number')
          this.CalcButton('=', 'equals')
        }
      }
      .width('100%')
      .padding(18)
      .backgroundColor('#F8FBFF')
      .borderRadius(26)

      Blank()
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20 })
    .backgroundColor('#EAF4FF')
  }
}
