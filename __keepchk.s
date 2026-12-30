/* SPDX-License-Identifier: 0BSD */

/* ================================================================
 *
 *	int keepchk_wrapper(const struct dos_mep *pme, const size_t offset,
 *			    struct dos_mep **ppmep)
 *
 * ================================================================ */
	.globl keepchk_wrapper
	.type keepchk_wrapper,@function
	.text
	.even

/* int keepchk_wrapper(const struct dos_mep *, size_t, struct dos_mep **); */
keepchk_wrapper:
	move.l (%sp)+,%a1
	jsr keepchk
	move.l %a1,-(%sp)
	move.l 12(%sp),%a1
	move.l %a0,(%a1)
	ext.w %d0
	ext.l %d0
	rts

	.size keepchk_wrapper,.-keepchk_wrapper
