/* SPDX-License-Identifier: 0BSD */

#ifndef IDHCPC_H
#define IDHCPC_H

typedef enum {
  NOERROR,
  ERR_NODEVICE,    /* デバイスエラー */
  ERR_NOIFACE,     /* インタフェースエラー */
  ERR_SOCKET,      /* ソケット作成エラー */
  ERR_CONNECT,     /* DHCP サーバポート接続エラー */
  ERR_BIND,        /* DHCP クライアントポート接続エラー */
  ERR_TIMEOUT,     /* タイムアウト */
  ERR_NAK,         /* DHCP サーバ要求拒否 */
  ERR_NOYIADDR,    /* IP アドレス取得エラー */
  ERR_NOLEASETIME, /* リース期間取得エラー */
  ERR_NOSID,       /* DHCP サーバ IP アドレス取得エラー */
  ERR_NOTKEPT,     /* 常駐していない */
  ERR_ALREADYKEPT, /* すでに常駐している */
} dherrno;

void idhcp_keeppr_and_exit(void);
int idhcp_freepr(const char *);

/**
 * @brief DHCP リース取得処理
 * @param verbose 非 0 でバーボーズモード
 * @param ifname インタフェース名
 * @param hostname ホスト名
 * @return エラーコード
 */
dherrno idhcp_request(const int, const char *, const char *);
dherrno idhcp_release(const int, const char *);
dherrno idhcp_get_remaining(const char *, const int, int *);

#endif /* IDHCPC_H */
