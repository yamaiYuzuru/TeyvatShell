from PySide6.QtQuick import QQuickWindow
from PySide6.QtTest import QTest
from PySide6.QtCore import Qt, QPoint
import os
os.environ['QT_QPA_PLATFORM']='offscreen'
from pathlib import Path
from PySide6.QtCore import QUrl, qInstallMessageHandler
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

app=QGuiApplication([])
engine=QQmlApplicationEngine()
errors=[]
qInstallMessageHandler(lambda level,ctx,msg:errors.append(msg))
# Match Hub.qml implicit sibling resolution. An explicit import hides QtQuick name collisions.
engine.loadData(b"""
import QtQuick
Window {
    id:w
    visible:true
    width:1280; height:720
    property string output:"test"
    property string editOutput:"test"
    property var widgetNames:["Clock","Calendar","Media","System","Notes","Photo"]
    property string page:"Apps"
    property int region:0
    property TeyvatPalette theme: TeyvatPalette {region:w.region}
    property var settings:({layouts:{test:{Calendar:{enabled:true},Media:{enabled:true},System:{enabled:true},Notes:{enabled:true},Photo:{enabled:true}}},motion:false,region:0,compact:false,opacity:92,dnd:false,wallpaper:""})
    property var metrics:({images:[],light:40,volume:32})
    property var apps:[{name:"Terminal",icon:""}]
    property var notes:[{appName:"Test",summary:"Message",body:"Body",actions:[{text:"Read"}]}]
    property var player:null
    property date now:new Date()
    property bool ready:true
    function icon(name){return ""}
    function change(k,v){settings=Object.assign({},settings,{[k]:v})}
    function show(tab,name){page=tab}
    property real clockX:cards.cards[0].x
    function send(k,v){}
    Bar { width:w.width; height:42; hub:w; activeId:1; occupied:[1,3]; outputName:"test" }
    DesktopCards { id:cards; anchors.fill:parent;hub:w;outputName:"test" }
    Phone {hub:w;visible:w.page!==""}
}
""",QUrl.fromLocalFile(str(Path(__file__).resolve().parents[1] / "teyvat" / "test.qml")))
if engine.rootObjects():
    win=engine.rootObjects()[0]
    for i,page in enumerate('Apps Control Journal Media Calendar Wallpapers Settings Power Home Widgets'.split()):
        win.setProperty('page',page)
        win.setProperty('region',i%8)
        for width in [1280,800,540]:
            win.setWidth(width)
            app.processEvents()
            assert not win.grabWindow().isNull()
    win.setWidth(1280)
    win.setProperty("page","")
    app.processEvents()
    start=int(win.property("clockX"))
    QTest.mousePress(win,Qt.LeftButton,Qt.NoModifier,QPoint(start+12,44))
    QTest.mouseMove(win,QPoint(start+102,64))
    QTest.mouseRelease(win,Qt.LeftButton,Qt.NoModifier,QPoint(start+102,64))
    app.processEvents()
    assert abs(win.property("clockX")-start-90)<2, (start,win.property("clockX"),errors)
    win.setProperty("editOutput","")
    QTest.mouseClick(win,Qt.LeftButton,Qt.NoModifier,QPoint(start+102,64))
    assert win.property("page")=="Calendar"
    win.setProperty("page","Home")
    app.processEvents()
    QTest.mouseClick(win,Qt.LeftButton,Qt.NoModifier,QPoint(640,703))
    assert win.property("page")==""
else:
    errors.append('Load failed')
assert not errors, '\n'.join(errors[:25])
print("10 pages x 3 widths rendered")
