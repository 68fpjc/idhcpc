/* SPDX-License-Identifier: 0BSD */

/*
 * メモリ管理情報/プロセス管理情報構造定義
 *				Written by Toshiyuki Murata
 *
 * NOT COPYRIGHTED
 *
 * 元の HAS 用定義を、keepchk.s から参照する GAS のオフセット定義へ
 * 置き換えている。以下のコメントは元の構造定義の説明を保持する。
 */

/*
 * psp / メモリ管理ポインタ
 *
 * pspPREVMEM:	直前のメモリブロック
 * pspKEEPFLAG:	常駐しているかどうかのフラグ（FFh...常駐）
 * pspMOTHER:	このメモリブロックを確保したプロセス
 * pspMEMEND:	メモリブロック末尾+1
 * pspNEXTMEM:	つぎのメモリブロック
 */
.equ pspKEEPFLAG, 4
.equ pspMOTHER, 4
.equ pspMEMEND, 8
.equ pspNEXTMEM, 12
.equ SIZEofMEMPTR, 16

        /*
         * メモリブロック正味 / PSP
         *
         * pspENVIRON:	環境（=a3）
         * pspEXITVEC:	終了時の戻りアドレス
         * pspABORTVEC:	CTRL+Cによる中断時の戻りアドレス
         * pspERRORVEC:	エラーによる中断時の戻りアドレス
         * pspCOMMANDLINE:	コマンドライン（=a2）
         * pspFILEHDLFLAG:	ファイルハンドルの使用状況
         * pspBSSADR:	bssの先頭アドレス
         * pspHEAPADR:	ヒープ先頭アドレス（＝BSSADR）
         * pspSTACKADR:	初期スタックアドレス（=a1）
         * pspMAMUSP:	親のUSP
         * pspMAMSSP:	親のSSP
         * pspMAMSR:	親のSR
         * pspABORTSR:	アボート時のSR
         * pspABORTSSP:	アボート時のSSP
         * pspTRAP10VEC - pspTRAP14VEC: trap #10 - #14
         * pspOSFLAG:	フラグ（0...親, -1...SHELL=〜で起動）
         * pspMODULENO:	EXEC モジュール番号（未公開）
         * pspNEXTPSP:	つぎのプロセス（未公開）
         * pspEXECPATH:	起動時のパス名
         * pspEXECNAME:	起動時のファイル名
         */
.equ SIZEofPSP, 236

    /*
     * バックグラウンドプロセス用定数/構造体定義
     *
     * thNMAX:	最大スレッド数
     * thUSER:	ユーザーモードで走る
     * thSUPER:	スーパーバイザモードで走る
     *
     * スレッド管理情報:
     * thNEXT, thWAITFLAG, thCOUNT, thLEVEL, thDOSCOMMAND, thPSP, thUSP,
     * thDREG, thAREG, thSR, thPC, thSSP, thINDOSF, thINDOSP, thBUFF,
     * thNAME, thWAITTIME
     *
     * スレッド間通信バッファ:
     * thCOMMDATALEN, thCOMMDATA, thCOMMCOMMAND, thCOMMID
     *
     * スレッド間通信コマンド:
     * thKILL: 破棄要求
     * thWAKEUP: アクティブにする
     * thSLEEP: スリープ要求
     * thISBUSY: スレッド間通信可能かどうか調べる
     *
     * エラーコード:
     * thCONFLICT: 同名のスレッドが存在する
     * thBUSY: スレッド間通信が受けつけられない
     * thNOMORE: これ以上スレッドを登録できない
     */
