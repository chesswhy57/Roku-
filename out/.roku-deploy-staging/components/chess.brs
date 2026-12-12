function init()
    fakeinit()
    m.menuonfoucs=true
    m.pieceselection=false
    m.thissquare=0
    m.xposition=540
    m.yposition=345
    m.selctedselctedsquare=-2
    m.top.setFocus(true)
    m.myLabel = m.top.findNode("myLabel")
    m.selection= m.top.findNode("options")
    m.myStartButton = m.top.findNode("nicebutton")
    m.myResignButton = m.top.findNode("resignbutton")
    m.myLabel.font.size=150
    m.validmovesss=[]
    m.piecesloc=[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63]
    m.myLabel.color="0x72D7EEFF"
    
    images=["wr","wn","wb","wk","wq","wb","wn","wr","wp","wp","wp","wp","wp","wp","wp","wp"]
    
    menuonfoucs=true
    for i = 0 to 15
        myRectangle = CreateObject("roSGNode", "Poster")
        myRectangle.width = 60
        myRectangle.height = 60
        myRectangle.id = "piece"+(i).toStr()   
        myRectangle.uri = "pkg:/images/"+images[i].toStr()+".png" 
        if i>7 then
            myRectangle.translation = [85+(i-8)*65+2.5, 85+65*(Int((i/8)))+2.5]
        else
            myRectangle.translation = [85+i*65+2.5, 85+65*0+2.5]
        end if
        m.top.appendChild(myRectangle)
    end for
    images=["bp","bp","bp","bp","bp","bp","bp","bp","br","bn","bb","bk","bq","bb","bn","br"]
    for i = 0 to 15
        myRectangle = CreateObject("roSGNode", "Poster")
        myRectangle.width = 60
        myRectangle.height = 60
        myRectangle.id = "piece"+(i+16).toStr()   
        myRectangle.uri = "pkg:/images/"+images[i].toStr()+".png" 
        if i>7 then
           myRectangle.translation = [85+(i-8)*65+2.5, 475+65*(Int((i/8)))+2.5]
        else
            myRectangle.translation = [85+(i)*65+2.5, 475+65*(Int((i/8)))+2.5]
        end if
        m.top.appendChild(myRectangle)
    end for
    for i = 0 to 27
        myRectangle = CreateObject("roSGNode", "Poster")
        myRectangle.width = 60
        myRectangle.height = 60
        myRectangle.id = "movedot"+(i).toStr()   
        myRectangle.uri = "pkg:/images/movedot.png" 
        myRectangle.visible=false
        m.top.appendChild(myRectangle)
    end for
    myRectangle = CreateObject("roSGNode", "Rectangle")
    myRectangle.width = 65
    myRectangle.height = 65
    myRectangle.id = "rect"+(1).toStr()   
    myRectangle.color = "0x00000000"   
    myRectangle.translation = [540, 345]
    m.top.appendChild(myRectangle)
    m.highlighter = m.top.findNode("rect1")
    poster = m.top.findNode("options")
    parent = poster.getParent()
    parent.appendChild(poster)
end function

function onKeyEvent(key as String, press as Boolean) as Boolean
    if press and not m.menuonfoucs and key="OK" and not m.pieceselection then 
        if m.selctedselctedsquare =-2
            m.selctedselctedsquare=(m.xposition-85)/65+((m.yposition-85)/65)*8
            if not listHas(m.piecesid,m.selctedselctedsquare) then m.selctedselctedsquare=-2
            if m.turn=1 
                if not listHas(m.pieceswhiteid,m.selctedselctedsquare) then m.selctedselctedsquare=-2
            else
                if not listHas(m.piecesblackid,m.selctedselctedsquare) then m.selctedselctedsquare=-2
            end if
            if m.selctedselctedsquare<>-2
                asdf=indexOf(m.piecesid,m.selctedselctedsquare)
                for a=0 to m.pieces[indexOf(m.piecesid,m.selctedselctedsquare)].count()-1
                    hi=m.top.findNode("movedot"+(a).toStr())
                    hi.translation=[85+65*(8*(m.pieces[asdf][a]/8-Int(m.pieces[asdf][a]/8)))+2.5,85+65*Int((m.pieces[asdf][a])/8)+2.5]
                    hi.visible=true
                end for
                m.validmovesss=m.pieces[indexOf(m.piecesid,m.selctedselctedsquare)]
            end if
        else
            
            m.thissquare=(m.xposition-85)/65+((m.yposition-85)/65)*8
            thissquare=(m.xposition-85)/65+((m.yposition-85)/65)*8
            m.tempid=indexOf(m.piecesloc,m.selctedselctedsquare)
            if listHas(m.validmovesss,thissquare)
                if indexOf(m.piecesloc,thissquare)<>-1 and listHas(m.validmovesss,thissquare)
                    a=indexOf(m.piecesloc,thissquare)
                    m.top.findNode("piece"+(a).toStr()).visible=false
                    m.piecesloc[a]=-1
                end if
                if m.turn=1
                    whitemove(m.selctedselctedsquare,thissquare)
                    m.turn=0
                else

                    blackmove(m.selctedselctedsquare,thissquare)
                    m.moves=m.moves+1
                    m.turn=1
                end if
                m.piecesloc[m.tempid]=thissquare
                if not m.pieceselection then controlprocedure()
                zxcv=m.top.findNode("piece"+(m.tempid).toStr())
                asdf=m.thissquare
                zxcv.translation=[85+65*(8*(asdf/8-Int(asdf/8)))+2.5,85+65*Int((asdf)/8)+2.5]
            end if
            for a=0 to 27
                hi=m.top.findNode("movedot"+(a).toStr())
                hi.visible=false
            end for
            m.selctedselctedsquare=-2
        end if
        
    end if
    if press and key="down" and not m.pieceselection  then
        if m.menuonfoucs then
            m.myResignButton.setFocus(true)
        else 
            if m.yposition<540 then
                m.yposition+=65
                m.highlighter.translation=[m.xposition,m.yposition]
            end if
        end if 
    end if
    if press and key="up" and not m.pieceselection then
        if  m.menuonfoucs then
            m.myStartButton.setFocus(true)
        else 
            if m.yposition>85 and not m.pieceselection then
                m.yposition-=65
                m.highlighter.translation=[m.xposition,m.yposition]
            end if 
        end if 
    end if
    
    if press and key="right" and not m.menuonfoucs and not m.pieceselection then
        if m.xposition<540 then
            m.xposition+=65
            m.highlighter.translation=[m.xposition,m.yposition]
            m.menuonfoucs=false 
        else 
             m.menuonfoucs=true
             m.highlighter.color = "0x00000000"   
        end if
    end if
    if press and key="left" and not m.menuonfoucs and not m.pieceselection then
        if m.xposition>85 then
            m.xposition-=65
            m.highlighter.translation=[m.xposition,m.yposition]
        end if        
    end if
    if press and key="left" and m.menuonfoucs and not m.pieceselection then
        m.highlighter.color = "0x00FFFF73"
        m.xposition=540
        m.yposition=345
        m.menuonfoucs=false
        m.highlighter.translation=[m.xposition,m.yposition]
        print m.menuonfoucs
        print m.xposition
        print m.yposition
    end if 
    if  m.pieceselection and press and key="replay"
        promation("r")
    end if
    if  m.pieceselection and press and key="options"
        promation("q")
    end if
    if  m.pieceselection and press and key="rewind"
        promation("b")
    end if
    if  m.pieceselection and press and key="fastforward"
        promation("n")
    end if
end function 


sub promation(types as string)
    a=indexOf(m.piecesloc,m.thissquare)
    print(a)
    if m.turn=0
        m.top.findNode("piece"+(a).toStr()).uri = "pkg:/images/"+"w"+types+".png" 
        m.board[m.thissquare]="w"+types
    else
        m.top.findNode("piece"+(a).toStr()).uri = "pkg:/images/"+"b"+types+".png" 
        m.board[m.thissquare]="b"+types
    end if
    m.pieceselection=false
    m.selection.visible="false"
end sub