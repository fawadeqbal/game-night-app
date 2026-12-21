"""The web app's CSS plus our logged design changes, for the extractors."""
import pathlib

CHANGES = pathlib.Path(__file__).with_name('design_changes.css')


def web_css(web_root, *files):
    css = [(pathlib.Path(web_root) / 'css' / f).read_text() for f in files]
    return '\n'.join([*css, CHANGES.read_text()])
