;;; early-init.el --- Generated from config.org; edit that instead -*- lexical-binding: t -*-

;; Defer garbage collection during startup; init.el restores a
;; sane value on `emacs-startup-hook'.
(setq gc-cons-threshold most-positive-fixnum)

;; init.el initializes packages explicitly.
(setq package-enable-at-startup nil)

;; Don't resize the frame when fonts/UI elements change during startup.
(setq frame-inhibit-implied-resize t)

;; Disable UI chrome before the first frame is created.
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
