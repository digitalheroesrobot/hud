"""Small PySide6 example used to verify native executable packaging."""

import argparse
import sys

from PySide6.QtCore import Qt
from PySide6.QtWidgets import QApplication, QLabel, QMainWindow


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--smoke-test", action="store_true")
    args, _ = parser.parse_known_args()

    app = QApplication(sys.argv)
    window = QMainWindow()
    window.setWindowTitle("HUD Desktop Runtime")
    window.resize(720, 420)

    label = QLabel("HUD Native Desktop Build")
    label.setAlignment(Qt.AlignmentFlag.AlignCenter)
    label.setStyleSheet(
        "background-color: #07131d; color: #45e6d0; "
        "font-size: 24px; font-weight: 600;"
    )
    window.setCentralWidget(label)

    if args.smoke_test:
        return 0

    window.show()
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())
