# MonoNui 設計與開發規範

本規範適用於 MonoNui 的 Flutter 介面、應用程式狀態與平台整合。介面採用 Material Design 3，狀態管理與依賴注入使用 Riverpod。首版以純 Dart 實作產品功能，並在適合原生加速的功能邊界保留替換實作的能力。

本規範參考 MonoAshi 的原版 M3 設計、Riverpod 儲存庫注入，以及 Rhodanthe 的原生橋接、工作 isolate 與 Dart 備援。以下版面數值、Riverpod 用法與 Rust 啟用條件是 MonoNui 的專案決定。 [MonoAshi 的 M3 規範][monoashi-m3] · [儲存庫注入][monoashi-providers] · [Rhodanthe Dart 整合][monoashi-native]

## 1. Material Design 3

採用原版 M3 的元件、語意色彩和互動狀態。Material 3 Expressive 變體需另行評估。共用設計值集中在 `lib/app/theme/`，元件外觀優先透過 `ThemeData` 配置。 [Flutter Material Design][flutter-material]

| 項目 | MonoNui 基準 |
| --- | --- |
| 色彩 | 在 App 主題集中建立亮色與暗色 `ColorScheme`，預設跟隨系統。功能頁透過 `ColorScheme` 取色，容器搭配對應的 `on…` 前景色。用 `surface`、`surfaceContainer*` 與 `outlineVariant` 建立內容層級和分隔。 |
| 字體 | 取用 `TextTheme` 的語意樣式，例如頁面標題用 `headlineSmall`、內文用 `bodyMedium`、操作用 `labelLarge`。保留系統文字縮放，驗證繁中與其他支援語系的字形回退、混排與換行。 |
| 間距 | 使用 4、8、12、16、24、32 邏輯像素的共用值。頁面水平留白在緊湊視窗從 16 起，其餘從 24 起，依可用空間調整。 |
| 形狀 | 沿用 MonoAshi 的圓角偏好，操作與輸入元件預設 12，卡片、列表容器與對話框預設 16，單位為邏輯像素。優先採圓角矩形，頭像與圓形進度等有明確幾何語意的元件採圓形。 |
| 元件 | 優先使用 Flutter 的 M3 元件。每個操作區以一個 `FilledButton` 標示主要動作，次要動作依層級使用 `OutlinedButton` 或 `TextButton`。無法復原且有資料損失風險的動作需說明影響並要求確認。 |
| 互動與動畫 | 保留元件的 hover、focus、pressed、selected 與 disabled 回饋。動畫用於說明視圖或狀態變化，尊重系統減少動畫的設定。 |

### 1.1 自適應版面

以 `LayoutBuilder` 的可用寬度或 `MediaQuery.sizeOf(context)` 的視窗尺寸決定佈局。版面也須考慮可用高度、系統安全區和螢幕鍵盤。

| 可用寬度（邏輯像素） | 預設做法 |
| --- | --- |
| < 600 | 單欄。需要頂層導覽時使用 `NavigationBar`，清單與詳情依序開啟。 |
| 600 至 < 840 | 使用 `NavigationRail`。內容有足夠寬度時可並排顯示清單與詳情。 |
| ≥ 840 | 依資訊量使用 `NavigationRail` 或常駐 `NavigationDrawer`。需要時同時顯示清單、詳情或可收合的輔助面板。 |

切換版型時維持當前目的地、選取項目與編輯中的資料。驗證斷點兩側及窄視窗放大文字的情境，確認內容未溢出、主要操作仍可到達。

### 1.2 可及性與回饋

- 可觸控的互動目標至少為 48 × 48 邏輯像素。一般文字與背景的對比至少為 4.5:1，狀態同時以文字或圖示表達。
- 自訂元件須保留語意與鍵盤操作。圖示按鈕須有可讀標籤，桌面介面須支援合理的焦點順序、可見焦點及鍵盤啟動。
- 畫面依實際流程處理初次載入、內容、空結果與失敗。重新整理時可保留既有內容並顯示更新狀態。表單錯誤應靠近對應欄位，並說明如何修正。 [Flutter 無障礙指南][flutter-a11y]

## 2. Flutter 架構與 Riverpod

採功能優先，依實際需要新增目錄。跨功能的元件至少有兩個實際使用處，或有一致主題與互動的要求，再移入共用層。

```text
lib/
  main.dart                 # 啟動並掛載 ProviderScope
  app/                     # App 殼層、主題、路由、跨功能組裝
  features/<feature>/
    presentation/          # 頁面與 Widget
    application/           # Riverpod provider、操作流程與畫面狀態
    domain/                # 領域模型、規則、儲存庫與運算介面
    data/                  # 儲存庫實作、資料來源、DTO 與轉換
  shared/                  # 通用 Widget、型別與工具
  infrastructure/native/  # 接入 Rust 時新增，管理 FFI 與平台實作
  l10n/                    # ARB 資源
test/                      # 對應 lib 的測試
```

- Widget 讀取狀態並送出使用者事件。應用層協調操作及狀態轉換，透過介面使用儲存庫或運算服務。資料層及原生實作負責 I/O、序列化與平台細節。領域層維持純 Dart，與 Flutter、Riverpod、平台 SDK 和原生型別隔離。
- Provider 建立並注入依賴。歸屬單一功能的綁定留在該功能的 `application/`，跨功能與平台選擇集中在 `app/`。跨功能依賴使用公開介面，Provider 依賴不得成環。
- 導覽集中在 App 路由。路由參數需有型別，外部連結經驗證後才允許導覽。頁面文案以 Flutter ARB 與 `gen_l10n` 管理，日期和數字依使用者語系格式化。

### 2.1 Provider 與生命週期

首版採與專案 Flutter／Dart SDK 相容的 Riverpod 3.x，使用手寫 provider。待有足夠的重複樣板，再評估全專案採用程式碼生成。 [Riverpod Provider 文件][riverpod-providers]

| 用途 | 用法 |
| --- | --- |
| 依賴與派生值 | 使用 `Provider` 注入介面實作，或由其他 provider 派生唯讀值。 |
| 非同步唯讀資料 | 一次性查詢使用 `FutureProvider`，連續事件使用 `StreamProvider`。 |
| 可由事件修改的狀態 | 同步狀態使用 `Notifier`，含非同步初始化或流程的狀態使用 `AsyncNotifier`。公開具業務語意的操作，例如 `save()`。 |
| UI 本地狀態 | 焦點、動畫控制器、游標或暫時展開狀態由對應 Widget 管理。跨 Widget 或須在切換版型時保留的狀態提升至能維持其生命週期的範圍。 |

- App 根節點掛載 `ProviderScope`。使用 `ref.watch` 建立反應式依賴，`ref.read` 在事件回呼呼叫命令，`ref.listen` 處理 Snackbar 等一次性 UI 副作用。高頻更新的區域可用 `select` 縮小重建範圍。 [Riverpod Ref 文件][riverpod-refs]
- 狀態採不可變資料、值相等與唯讀集合。以 `AsyncValue` 或密封型別明確表示非同步狀態，並透過型別化錯誤對應可翻譯的 UI 訊息。
- 頁面或參數範圍的 Provider 優先使用自動釋放。只有工作階段級狀態、跨頁作業或有明確保留需求的快取才延長生命週期。用 `ref.onDispose` 清理其管理的訂閱、計時器及可取消工作。非同步操作須處理釋放與過期結果。 [Riverpod 自動釋放文件][riverpod-dispose]
- 寫入須定義重複提交、失敗重試及競態行為。自動重試僅用於可安全重跑的暫時性失敗，寫入、平台不支援與資料無效須有明確處理。 [Riverpod 3.0 重試說明][riverpod-v3]

## 3. Rust FFI 預留規範

### 3.1 首版的 Dart 介面

第一個有明確原生加速候選的功能，應在自身 `domain/` 定義具名的 Dart 介面，描述該功能真正需要的操作。輸入與輸出採不可變的 Dart 型別，耗時操作提供非同步介面，成功、錯誤與取消語意由功能合約定義。Provider 預設回傳 Dart 實作，並可在測試以 fake 覆寫。首版的 Flutter 開發、建置和測試只需 Flutter／Dart 工具鏈。

同一個功能的呼叫方向為 `Widget → Provider／Notifier → Dart 介面 → Dart 或原生實作`。待量測或平台能力確認確有需求，在 `infrastructure/native/` 新增 Rust adapter，並由 Provider 選擇實作。維持呼叫端的狀態流程與使用者可見結果。

### 3.2 啟用原生實作時

參考 Rhodanthe 的做法，Rust 提供 C ABI，Dart 端由 `dart:ffi` adapter 管理繫結、指標與緩衝區。實際操作、ABI 符號與目標平台在第一項原生功能確定後定稿。 [Rhodanthe Rust 工作區][monoashi-rust] · [Dart C interop][dart-ffi] · [Rust FFI][rust-ffi]

| 邊界 | 必須定義的行為 |
| --- | --- |
| ABI 與資料合約 | 使用 `extern "C"`、固定寬度欄位和 C 相容配置。以 ABI 版本與能力探測檢查相容性。文字緩衝區若採 UTF-8，長度以位元組計算。文字範圍另明訂偏移單位，如採 Dart 的 UTF-16 碼元，須測試代理對邊界。 |
| 資源與錯誤 | 每個緩衝區和 opaque handle 都須定義所有權、有效期與配對釋放函式。釋放交由原分配端。原生失敗轉成明確的狀態碼，再由 adapter 映射為 Dart 錯誤。Rust panic 不得跨越 ABI。 |
| 執行與競態 | 阻塞呼叫在背景 isolate 執行，由該 isolate 管理原生 handle。同一 handle 的呼叫按合約序列化，關閉時先停止收新工作，再等使用中的原生呼叫結束後釋放。超時或畫面失效即停止等待或丟棄結果，除非 ABI 提供取消能力，原生工作仍可執行至完成。 |
| 回退 | 原生庫缺失、平台不支援或 ABI／能力檢查失敗時沿用 Dart 路徑。執行期間的回退僅適用於可安全重跑的操作，已可能提交的寫入先確認結果。若納入 Web，以條件匯入隔離 `dart:ffi`，使用 Dart 實作或明確呈現能力不可用。 |
| 發布 | 啟用前確認目標平台及架構，再鎖定 Rust 工具鏈，於各支援平台驗證實際發布產物能載入、完成版本探測及一次代表性呼叫。原生輸入與輸出先驗證長度、範圍及錯誤型別，再交由上層使用。 |

## 4. 程式碼與驗收

- 沿用 `flutter_lints`，實作 App 殼層時於 `analysis_options.yaml` 啟用 `strict-casts`、`strict-inference`、`strict-raw-types`。使用 `package:mono_nui/...` 匯入，優先使用 `const` 建構子與 `final` 欄位。Future 須等待，或以 `unawaited()` 表達意圖並確保錯誤有處理。
- `build()` 保持同步且純粹。大量清單採惰性建立，昂貴運算移至 UI 更新流程之外。手動訂閱由建立者清理，`await` 後使用 `BuildContext` 前檢查 `context.mounted`。
- 已知的 I/O 或資料格式錯誤在層邊界轉換。日誌透過 `dart:developer` 或統一記錄器，保留診斷所需資訊並排除權杖、個資與使用者內容。平台憑證使用安全儲存，伺服器機密保留在後端。
- 升級或新增依賴時檢查 SDK 相容性、發布者、授權、維護及平台支援。應用程式提交 `pubspec.lock`。

每項變更依影響面驗收，以下格式化、靜態分析與測試命令須在合併前通過，建立 CI 時納入同一組檢查。

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

| 變更 | 驗收內容 |
| --- | --- |
| 建立 App 殼層與首個功能 | App 根節點有 `ProviderScope`，主題可隨系統切換，第一個適合原生加速的功能可透過 provider 切換測試實作。確認純 Dart 路徑的建置與測試可獨立執行。 |
| 新增或修改畫面 | 檢查亮色、暗色、可觸控區、鍵盤焦點、文字縮放與受影響的視窗寬度。以 Widget 測試確認關鍵互動及空白、載入、錯誤畫面。 |
| 新增或修改 Provider | 用隔離的 `ProviderContainer` 覆寫外部依賴，檢查實際適用的成功、失敗、重試、釋放或過期結果。商業邏輯以 80% 行覆蓋率為目標。 |
| 新增關鍵端到端流程 | 以整合測試覆蓋完整使用流程。對容易發生視覺回歸的共用元件使用 Golden 測試。 |
| 啟用或修改 Rust 實作 | 執行 Rust 格式、Clippy 和測試。對 Dart 與 Rust 實作執行同一組合約測試，涵蓋邊界值、失敗回退、超時、相容性與資源釋放，並檢查原生發布產物。 |

[monoashi-m3]: https://github.com/heyairu/Monogatari-Assistant-FE/blob/fe00aec61a21bc03baafaf1d9e2508f76220cf54/MATERIAL_DESIGN_3_GUIDELINES.md
[monoashi-providers]: https://github.com/heyairu/Monogatari-Assistant-FE/blob/fe00aec61a21bc03baafaf1d9e2508f76220cf54/dart_edition/lib/presentation/providers/repository_providers.dart
[monoashi-native]: https://github.com/heyairu/Monogatari-Assistant-FE/blob/fe00aec61a21bc03baafaf1d9e2508f76220cf54/dart_edition/lib/infrastructure/rhodanthe/README.md
[monoashi-rust]: https://github.com/heyairu/Monogatari-Assistant-FE/blob/fe00aec61a21bc03baafaf1d9e2508f76220cf54/dart_edition/rust/README.md
[flutter-material]: https://docs.flutter.dev/ui/design/material
[flutter-a11y]: https://docs.flutter.dev/ui/accessibility
[riverpod-providers]: https://riverpod.dev/docs/concepts2/providers
[riverpod-refs]: https://riverpod.dev/docs/concepts2/refs
[riverpod-dispose]: https://riverpod.dev/docs/concepts2/auto_dispose
[riverpod-v3]: https://riverpod.dev/docs/whats_new
[dart-ffi]: https://dart.dev/interop/c-interop
[rust-ffi]: https://doc.rust-lang.org/nomicon/ffi.html
