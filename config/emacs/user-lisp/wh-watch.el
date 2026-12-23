;;; wh-watch.el --- -*- lexical-binding: t -*-

;;; Commentary:

;;; Code:

(defgroup wh-watch nil
  "Watch things."
  :group 'emacs)

(defcustom wh-watch-player "mpv"
  "The video player."
  :type 'string
  :group 'wh-watch)

(defcustom wh-watch-player-args nil
  "List of arguments to pass to the video player."
  :type '(repeat string)
  :group 'wh-watch)

(defcustom wh-watch-streams nil
  "Favorite streams."
  :group 'wh-watch
  :type '(repeat string))

(defun wh-watch-url-video-player (url &optional timecode)
  "Watch URL in appropriate video player at the given TIMECODE."
  (apply #'start-process
         wh-watch-player nil wh-watch-player
         (append wh-watch-player-args
                 (when timecode (list "--start" timecode))
                 (list url))))

;;;###autoload
(defun wh-watch-stream (stream)
  "Open STREAM in external player."
  (interactive "sChannel: ")
  (wh-watch-url-video-player (format "https://twitch.tv/%s" stream)))

;;;###autoload
(defun wh-watch-video (video)
  "Open VIDEO in external player."
  (interactive "sURL: ")
  (wh-watch-url-video-player video))

;;;###autoload
(defun wh-watch-video-at (video timecode)
  "Open VIDEO in external player at TIMECODE."
  (interactive "sURL: \nsTimecode: ")
  (wh-watch-url-video-player video timecode))

(provide 'wh-watch)

;;; wh-watch.el ends here.
