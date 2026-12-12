'Fix pawn promotion
'When pawn promotes does not check the contorol of the new queen
'Try removing pieces and piecesid to speed it up
'removininvalid pins is borken
function fakeinit()
    m.board=["wr","wn","wb","wk","wq","wb","wn","wr",
     "wp","wp","wp","wp","wp","wp","wp","wp",
     "bl","bl","bl","bl","bl","bl","bl","bl",
     "bl","bl","bl","bl","bl","bl","bl","bl",
     "bl","bl","bl","bl","bl","bl","bl","bl",
     "bl","bl","bl","bl","bl","bl","bl","bl",
     "bp","bp","bp","bp","bp","bp","bp","bp",
     "br","bn","bb","bk","bq","bb","bn","br"]
    m.mem=[]
    m.players=1
    if m.players=1 then
        if Rnd(2)=1 then
            players=[1,0]'0 no player| 1 white | 2 black
        else
            players=[0,1]
        end if
    else
        players=[1,2]
    end if
    m.piecesid=[]
    m.pieces=[]
    m.turn=1
    m.moves=1
    m.pieceswhite=[]
    m.pieceswhiteid=[]
    m.piecesblack=[]
    m.piecesblackid=[]
    m.blackcheck=[]
    m.whitecheck=[]
    m.enpassent=-1
    m.enpassentside=0
    m.d50move=[0,0]'capture, pawn
    m.whitecastle=[True,True,True]' queen , king ,king moved
    m.blackcastle=[True,True,True]
    m.gameover=False
    m.abcindex =["a","b","c","d","e","f","g","h"] 'for locate
    m.controlw=[0,1,1,1,1,1,1,0,1,1,1,4,4,1,1,1,2,2,3,2,2,3,2,2,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,-2,-2,-3,-2,-2,-3,-2,-2,-1,-1,-1,-4,-4,-1,-1,-1,0,-1,-1,-1,-1,-1,-1,0]
    m.controlb=[0,1,1,1,1,1,1,0,1,1,1,4,4,1,1,1,2,2,3,2,2,3,2,2,0,0,0,0,0,0,0,0,0,0,0,
    0,0,0,0,0,-2,-2,-3,-2,-2,-3,-2,-2,-1,-1,-1,-4,-4,-1,-1,-1,0,-1,-1,-1,-1,-1,-1,0]
    move ="a8"
    
    
    controlprocedure()
   
end function 

sub whitemovemade(thepiece as integer,themove as integer)
    
    whitemove(thepiece,themove)
    
end sub

sub moveblack(thepiece as integer,themove as integer)
    m.turn=1
    blackmove(thepiece,themove)
end sub


function indexOf(arr as object, target as dynamic) as integer
    for i = 0 to arr.count() - 1
        if arr[i] = target then return i
    end for
    return -1
end function

function listHas(arr as object, val as integer) as boolean
    for each item in arr
        if item = val then return true
    end for
    return false
end function

''''''''''''''''''''''''''''''''''''''''''''''''
'''''''''''''''''''''''''''''''''''''''''''''''''
''''''''''''''''''''''''''''''''''''''''''''''''''

sub FEN()
    tempstring=""
    count=0
    for i=7 to 0 step -1 
        count=0
        for k=7 to 0 step -1
            if m.board[i*8+k]="bl"
                count=count+1
            end if
            if m.board[i*8+k]<>"bl"
                
                t=right(m.board[i*8+k],1)
                if Left(m.board[i*8+k],1)="w" then t=UCase(right(m.board[i*8+k],1))
                if count<>0
                    tempstring=tempstring+count.toStr()+t
                else
                    tempstring=tempstring+t

                end if
                count=0
            end if
            
        end for
        if count<>0 then tempstring=tempstring+count.toStr()
        if not i=0 then tempstring=tempstring+"/"   
    end for
    if m.turn =1 
        tempstring=tempstring+" w "
    else
        tempstring=tempstring+" b "
    end if
    if  not(m.whitecastle[0] or m.whitecastle[1] or m.blackcastle[0] or m.blackcastle[1])
        tempstring=tempstring+"-"
    else
        if m.whitecastle[1] then tempstring=tempstring+"K"
        if m.whitecastle[0] then tempstring=tempstring+"Q"
        if m.blackcastle[1] then tempstring=tempstring+"k"
        if m.blackcastle[0] then tempstring=tempstring+"q"
    end if
    sad=["h","g","f","e","d","c","b","a"]
    if m.enpassent=0
        tempstring=tempstring+" - "
    else
        hi = sad[m.enpassent mod 8].toStr()+(Int(m.enpassent/8)+1).toStr()
        tempstring=tempstring+" "+hi.toStr()+" "
    end if
    if m.d50move[0]>m.d50move[1]
        tempstring=tempstring+m.d50move[1].toStr()+" "
    else
        tempstring=tempstring+m.d50move[0].toStr()+" "
    end if
    tempstring=tempstring+m.moves.toStr()
    m.mem.push(tempstring)

end sub

sub validincheckmoves(a as integer,places as integer,change as integer,color as string)
    print("reached validincheckmoves")
    if color="b"
        while places<>change
            m.blackcheck.push(a+places)
            places=places-change
        end while
        m.blackcheck.push(a+places)
       
    end if
    if color="w"
        while places<>change
            m.whitecheck.push(a+places)
            places=places-change
        end while
        m.whitecheck.push(a+places)
    end if
end sub
'''Check this function 
function removinginvalidmove(piecestemp,piecestempid,sidebw as string)' might change to sidebw 
    if sidebw="wk"
        tempcheck=m.whitecheck
    else
        tempcheck=m.blackcheck
    end if
    firsttemploop=0
    for firsti=0  to piecestemp.count()-1 'mabye change firsttemploop to firsti if it causes errors
        if piecestempid[firsttemploop]<>indexOf(m.board,sidebw)
            temploop=0
            for lasti=0 to piecestemp[firsttemploop].count()-1'mabye remove -1
                if not listHas(tempcheck,piecestemp[firsttemploop][temploop]) 'cahnge lasti to temploop i think
                    piecestemp[firsttemploop].delete(temploop)
                    temploop-=1
                end if
                if 0=piecestemp[firsttemploop].count()'change to []==piecesblack[firsti]
                    piecestemp.delete(firsttemploop)
                    piecestempid.delete(firsttemploop)
                    firsttemploop-=1
                    exit for
                end if
                if temploop>=piecestemp[firsttemploop].count() then exit for 'break
                temploop+=1
            end for
        end if
        firsttemploop+=1
        if firsttemploop=piecestemp.count() then exit for
    end for
    templist=[piecestemp,piecestempid]
    return templist
end function
' #############################################
' ###################Fix vvvvvvvv######################
sub removinginvalidpins(a as integer,thepinpiece as integer,change as integer, places as integer)
    print("reached removinginvalidpins")
    pinpiece=indexOf(m.piecesid,thepinpiece)
    temploop=0
    if pinpiece=-1
        return
    end if
    print "ok"
    while temploop <= m.pieces[pinpiece].count()-1
        if not abs(change)=1'try combining it??
            if m.pieces[pinpiece][temploop] mod abs(change)<>a mod abs(change) and m.pieces[pinpiece][temploop]<>places 'fix for all directions###
                m.pieces[pinpiece].delete(temploop)
                temploop-=1
            end if
        else 
            if Int(m.pieces[pinpiece][temploop]/abs(change))<>Int(a/abs(change)) and m.pieces[pinpiece][temploop]<>places
                m.pieces[pinpiece].delete(temploop)
                temploop-=1
            end if
        end if
        if temploop=m.pieces[pinpiece].count()-1 then exitwhile
        temploop+=1
    end while
end sub
sub checkforpins(a as integer,borderL=-3 as integer,borderR=-3 as integer ,change=-8 as integer,types="r" as string)
    places=0
    apin=-2'59,0,-3,-9,"b"
    cfpC=Left(m.board[a],1) 'the color
    if cfpC="w"
        cfpOC="b"
    else
        cfpOC="w"
    end if
    while a+places>0 and a+places<64 and (a) mod 8<>borderL and (a+1) mod 8<>borderR
        places=places+change
        if a+places<0 or a+places>63 or (a) mod 8=borderL or (a+1) mod 8=borderR then exitwhile'Mabye remove +places for mode
        if Left(m.board[a+places],1)=Left(m.board[a],1) and m.board[a+places]<>"bl" and apin=-2 then apin=a+places' put cfpC if break
        if m.board[a+places]<>"bl" 
            if (m.board[a+places]=cfpOC+types or m.board[a+places]=cfpOC+"q") and apin<>-2
                print "it did it"
                removinginvalidpins(a,apin,change,a+places)
            else
                if apin<>a+places 'and apin<>-2
                    apin=-2
                    exitwhile
                end if
            end if
        end if

        if (m.board[a+places]=cfpOC+types or m.board[a+places]=cfpOC+"q") and apin=-2
            print("from checkforpins| cahnge "+str(change))
            validincheckmoves(a,places,change,Left(m.board[a],1))
            exitwhile'Remove this mabye
        end if
        if a+places<0 or a+places>64 or (a+places) mod 8=borderL or (a+1+places) mod 8=borderR
            apin=-2
            exit while
        end if
    end while
end sub

sub controlchanges(a as integer,move as integer,color as integer,notcheck=True as boolean)
    if color =1
        m.controlw[(a+move)]=m.controlw[(a+move)]+color
    else
        m.controlb[(a+move)]=m.controlb[(a+move)]+color
    end if
    if color=1 then 
        tcolor="w" 
    else 
        tcolor="b" 
    end if
    if tcolor="w" and a+move = indexOf(m.board,"bk") then
        m.blackcheck.push(a)
    end if
    if tcolor="b" and a+move=indexOf(m.board,"wk") then
        m.whitecheck.push(a)
    end if
    if Left(m.board[a+move],1)<>tcolor or m.board[a+move]="bl"
        m.pieces[m.pieces.count()-1].push(a+move)
    end if
end sub
sub checkknight(a as integer,colors as string,ids=-20 as integer)
    m.piecesid.push(a)
    m.pieces.push([])
    if colors="w"
        color=1
    else
        color=-1
    end if
    'right
    if (a+1) mod 8<>0 and (a+2) mod 8<>0
        if a>7 then controlchanges(a,-6,color)
        if a<56 then controlchanges(a,10,color)
    end if
    'left
    if (a) mod 8<>0 and (a+7) mod 8<>0 
        if a>7 then controlchanges(a,-10,color)
        if a<56 then controlchanges(a,6,color)
    end if
    'up
    if a>14
        if (a) mod 8<>0 then controlchanges(a,-17,color)
        if (a+1) mod 8<>0 then controlchanges(a,-15,color)
    end if 
    'down
    if a<48
        if (a) mod 8<>0 then controlchanges(a,15,color)
        if (a+1) mod 8<>0 then controlchanges(a,17,color)
    end if

end sub
sub checkking(a as integer,colors as string,ids=-20 as integer)
    m.piecesid.push(a)
    m.pieces.push([])
    if colors="w"
        color=1
    else
        color=-1
    end if
    if (a+1) mod 8<>0 then controlchanges(a,1,color) 
    if (a) mod 8<>0 then controlchanges(a,-1,color) 
    if a<56 then controlchanges(a,8,color)
    if a>7 then controlchanges(a,-8,color)
    if a mod 8 <>0 and a>7 then controlchanges(a,-9,color)
    if (a+1) mod 8 <> 0 and a>7 then controlchanges(a,-7,color)
    if a mod 8 <> 0 and a<56 then controlchanges(a,7,color)
    if (a+1) mod 8 <> 0 and a<56 then controlchanges(a,9,color)

end sub
sub slidepiece(a as integer, color as integer, change as integer, lefthit =-2 as integer , righthit =-2 as integer )
    hitpiece=0
    places=0
    while hitpiece=0
        places=places+change
        
        if a+places>63 or a+places<0 'or (a+1) mod 8=righthit or (a) mod 8=lefthit
            exitwhile
        end if
        if (a+places+1) mod 8=righthit or (a+places) mod 8=lefthit or m.board[(a+places)]<>"bl"
            hitpiece=1
        end if
        controlchanges(a,places,color)
        
    end while
end sub

sub checkbishop(a as integer,color as string,ids=-20 as integer)
    if not listHas(m.piecesid,a)
        m.piecesid.push(a)
        m.pieces.push([])
    end if
    if color="w"
        tempcolor=1
    else
        tempcolor=-1
    end if
    slidepiece(a,tempcolor,9,-2,0)
    slidepiece(a,tempcolor,7,0,-2)
    slidepiece(a,tempcolor,-7,-2,0)
    slidepiece(a,tempcolor,-9,0,-2)
end sub
sub checkrook(a as integer,color as string,ids=-20 as integer)
    if not listHas(m.piecesid,a)'fix ??????
        m.piecesid.push(a)
        m.pieces.push([])
    end if
    if color="w"
        tempcolor=1
    else
        tempcolor=-1
    end if
    slidepiece(a,tempcolor,1,-2,0)
    slidepiece(a,tempcolor,-1,0,-2)
    slidepiece(a,tempcolor,8,-2,-2)
    slidepiece(a,tempcolor,-8,-2,-2)
end sub
sub checkpawn(a as integer,color as string,ids=-20 as integer)
    m.piecesid.push(a)
    m.pieces.push([])
    if color="w" then
        'if a>55 then m.board[a]="wq" 'return     
        
        if (a+1) mod 8 <>0
            m.controlw[(a+9)]=m.controlw[(a+9)]+1
            if a+9= indexOf(m.board,"bk") then m.blackcheck.push(a)
            if (Left(m.board[a+9],1)<>color) and (m.board[a+9]<>"bl" or a+9=m.enpassent) then m.pieces[m.pieces.count()-1].push(a+9)
        end if
        if (a) mod 8<>0
            m.controlw[(a+7)]=m.controlw[(a+7)]+1
            if a+7= indexOf(m.board,"bk") then m.blackcheck.push(a)
            if (Left(m.board[a+7],1)<>color) and (m.board[a+7]<>"bl"or a+7=m.enpassent) then m.pieces[m.pieces.count()-1].push(a+7)
        end if
        if m.board[a+8]="bl"
            m.pieces[m.pieces.count()-1].push(a+8)
            if a>7 and a<16 and m.board[a+16]="bl"
                m.pieces[m.pieces.count()-1].push(a+16)
            end if
        end if
    else
        'if a<8 then m.board[a]="bq" 'return     
        if (a+1) mod 8 <>0
            m.controlb[(a-7)]=m.controlb[(a-7)]-1
            if a-7= indexOf(m.board,"wk") then m.whitecheck.push(a)
            if (Left(m.board[a-7],1)<>color ) and (m.board[a-7]<>"bl" or a-7=m.enpassent) then m.pieces[m.pieces.count()-1].push(a-7)''Possible error
        end if
        if (a) mod 8<>0
            m.controlb[(a-9)]=m.controlb[(a-9)]-1
            if a-9= indexOf(m.board,"wk") then m.whitecheck.push(a)
            if (Left(m.board[a-9],1)<>color) and (m.board[a-9]<>"bl" or a-9=m.enpassent) then m.pieces[m.pieces.count()-1].push(a-9)
        end if
        if m.board[a-8]="bl"
            m.pieces[m.pieces.count()-1].push(a-8)
            if a>47 and a<56 and m.board[a-16]="bl"
                m.pieces[m.pieces.count()-1].push(a-16)
            end if
        end if
    end if
end sub

sub controlprocedure()
    print "doing it"
    m.blackcheck=[]
    m.whitecheck=[]
    m.piecesid=[]
    m.pieces=[]
    m.pieceswhite=[]
    m.pieceswhiteid=[]
    m.piecesblack=[]
    m.piecesblackid=[]
    checkcontrol()'mabye check
    for i=0 to m.piecesid.count()-1 
        if Left(m.board[m.piecesid[i]],1)="w"
            m.pieceswhite.push(m.pieces[i])
            m.pieceswhiteid.push(m.piecesid[i])
        end if
    end for
    for i=0 to m.piecesid.count()-1
        if(Left(m.board[m.piecesid[i]],1)="b" and  m.board[m.piecesid[i]]<>"bl")
            m.piecesblack.push(m.pieces[i])
            m.piecesblackid.push(m.piecesid[i])
        end if
    end for

    bkposition=indexOf(m.board,"bk")
    wkposition=indexOf(m.board,"wk")
    'New
    blackKingValidMove=True
    whiteKingValidMove=True
'    The try parts 
    if indexOf(m.piecesblackid,bkposition)=-1 then blackKingValidMove=false
    if indexOf(m.pieceswhiteid,wkposition)=-1 then whiteKingValidMove=false 
    print blackKingValidMove
    if blackKingValidMove
        indexss=indexOf(m.piecesblackid,bkposition)
        hi=0
        print "hi"
        print hi
        print m.piecesblack[indexss].count()
        while m.piecesblack[indexss].count()>hi
            print m.controlw[m.piecesblack[indexss][hi]]
            if m.controlw[m.piecesblack[indexss][hi]]<>0 
                m.piecesblack[indexss].delete(hi)'might cahnge indexss to indexOf(m.piecesblackid.index,bkposition)
                hi--
            end if
            hi++
        end while
    end if
    if whiteKingValidMove
        indexss=indexOf(m.pieceswhiteid,wkposition)
        hi=0
        
        while m.pieceswhite[indexss].count()>hi
            print "hi"
            print hi
            print m.pieceswhite[indexss][hi]
            if m.controlb[m.pieceswhite[indexss][hi]]<>0 
                m.pieceswhite[indexss].delete(hi)'might cahnge indexss to indexOf(m.piecesblackid.index,bkposition)
                hi--
            end if
            hi++
        end while
    end if
    if m.blackcastle[2]
        if m.board[63]="bl" then m.blackcastle[0]=false   
        if m.board[59]="bl" or not (m.blackcastle[0] or m.blackcastle[1]) then 
            m.blackcastle[2]=false    
            m.blackcastle[1]=false  
            m.blackcastle[0]=false  
        end if
        if m.board[56]="bl" then m.blackcastle[1]=false
        
        if m.blackcheck.count()=0 and m.controlw[61]=0 and m.controlw[62]=0 and m.controlw[60]=0
            if m.board[62]="bl" and m.board[61]="bl" and m.board[60]="bl" and m.blackcastle[0]
                m.piecesblack[indexOf(m.piecesblackid,bkposition)].push(61)
            end if
        end if
        if m.blackcheck.count()=0 and m.controlw[57]=0 and m.controlw[58]=0 
            if m.board[57]="bl" and m.board[58]="bl" and m.blackcastle[1]
                m.piecesblack[indexOf(m.piecesblackid,bkposition)].push(57)' change indexOf(m.piecesblackid,bkposition) to indexss
            end if
        end if
    end if
    if m.whitecastle[2]
        if m.board[7]="bl" then m.whitecastle[0]=false   
        if m.board[3]="bl" or not (m.whitecastle[0] or m.whitecastle[1]) then
            m.whitecastle[1]=false    
            m.whitecastle[0]=false    
            m.whitecastle[2]=false    
        end if
        if m.board[0]="bl" then m.whitecastle[1]=false
        if m.whitecheck.count()=0 and m.controlb[5]=0 and m.controlb[6]=0 and m.controlb[4]=0
            if m.board[4]="bl" and m.board[5]="bl" and m.board[6]="bl" and m.whitecastle[0]
                m.pieceswhite[indexOf(m.pieceswhiteid,wkposition)].push(5)
            end if
        end if
        if m.whitecheck.count()=0 and m.controlb[1]=0 and m.controlb[2]=0 
            if m.board[1]="bl" and m.board[2]="bl" and m.whitecastle[1]
                m.pieceswhite[indexOf(m.pieceswhiteid,wkposition)].push(1)' change indexOf(m.piecesblackid,bkposition) to indexss
            end if
        end if
    end if        
'       ##############
    if m.blackcheck.count()<>0
        templist=removinginvalidmove(m.piecesblack,m.piecesblackid,"bk")
        m.piecesblack=templist[0]
        m.piecesblackid=templist[1]
    end if
    if m.whitecheck.count()<>0
        templist=removinginvalidmove(m.pieceswhite,m.pieceswhiteid,"wk")
        m.pieceswhite=templist[0]
        m.pieceswhiteid=templist[1]
    end if
    for i=0 to 7
        tempstring=""
        for l=0 to 7
            tempstring= tempstring+ m.board[i*8+l].toStr()+" "
        end for
        tempstring=tempstring+" | "
        for l=0 to 7
            tempstring= tempstring+ m.controlw[i*8+l].toStr()+" "
        end for
        tempstring=tempstring+" | "
        for l=0 to 7
            tempstring= tempstring+ m.controlb[i*8+l].toStr()+" "
        end for

        print tempstring
    end for
    print "White Moves "
    print FormatJson(m.pieceswhite)
    print "White check"
    print FormatJson(m.whitecheck)
    if m.d50move[0]=0 or m.d50move[1]=0 then m.mem=[]
    FEN()
    templist=m.mem
    possible=[]
    A=0
    'while A < m.mem.count()
        'if indexOf(m.mem,m.mem[a]) =-1
            'templist.delete(a)
        'else 
            'possible.push(a)
        'end if
    'end while
    print m.mem
    print m.d50move
end sub

sub checkcontrol()
    for a =0 to 63
        m.controlb[a]=0
        m.controlw[a]=0
    end for
    for a=0 to 63
        hi=0
        if Right(m.board[a],1)="r" then 
            checkrook(a,Left(m.board[a],1))
        elseif Right(m.board[a],1)="b"
            checkbishop(a,Left(m.board[a],1))
        elseif Right(m.board[a],1)="q"
            checkbishop(a,Left(m.board[a],1))
            checkrook(a,Left(m.board[a],1))
        elseif Right(m.board[a],1)="k"
            checkking(a,Left(m.board[a],1))
        elseif Right(m.board[a],1)="n"
            checkknight(a,Left(m.board[a],1))
        elseif Right(m.board[a],1)="p"
            checkpawn(a,Left(m.board[a],1))
        end if
        if 3=2
            hji = m.pieces[a].count()
        end if 
        if  m.board[a]<>"bl" and m.pieces[indexOf(m.piecesid,a)].count()=0 ''''''Fix??????????
            m.pieces.delete(indexOf(m.piecesid,a))
            m.piecesid.delete(indexOf(m.piecesid,a))
        end if
    end for
    eachCheckForPins(indexOf(m.board,"bk"))
    eachCheckForPins(indexOf(m.board,"wk"))
end sub
sub eachCheckForPins(types as integer)
    checkforpins(types,-3,-3-8)
    checkforpins(types,-3,-3,8)
    checkforpins(types,-3,0,1)
    checkforpins(types,0,-3,-1)
    checkforpins(types,-3,0,-7,"b")
    checkforpins(types,-3,0,9,"b")
    checkforpins(types,0,-3,7,"b")
    checkforpins(types,0,-3,-9,"b")
end sub
sub whitemove(thepiece as integer,themove as integer)

    m.d50move[0]=m.d50move[0]+1
    m.d50move[1]=m.d50move[1]+1
    if m.pieceswhite.count()=0 or (m.pieceswhite.count())=0 or m.d50move[0]=100 or m.d50move[1]=100 
        gameover=True
        print("Game is over")
        return
    end if
    moveto=themove
    indexs=thepiece
    if m.board[indexs]="wp" then m.d50move[1]=0
    if m.board[moveto]<>"bl" then m.d50move[0]=0

    if indexs>7 and indexs<16 and moveto>23 and moveto<32 and m.board[indexs]="wp"
            m.enpassent=moveto-8
            m.enpassentside=8
    end if
    if m.board[indexs]="wp" and moveto>55 
        m.selection.visible="true"
        m.pieceselection=true
        
    end if
    if moveto=m.enpassent and m.enpassentside<>8
        m.board[m.enpassent+m.enpassentside]="bl"
        a=indexOf(m.piecesloc,moveto+m.enpassentside)
        m.top.findNode("piece"+(a).toStr()).visible=false
    end if
    if moveto=5 and m.board[indexs]="wk" and indexs=3
        m.board[7]="bl"
        m.board[4]="wr"
        a=indexOf(m.piecesloc,7)
        m.top.findNode("piece"+(a).toStr()).translation=[85+65*4+2.5,85+2.5]
        m.piecesloc[a]=4
    end if
    if moveto=1 and m.board[indexs]="wk" and indexs=3
        m.board[0]="bl"
        m.board[2]="wr"
        a=indexOf(m.piecesloc,0)
        m.top.findNode("piece"+(a).toStr()).translation=[85+65*2+2.5,85+2.5]
        m.piecesloc[a]=2

    end if
    m.board[moveto]=m.board[indexs]
    m.board[indexs]="bl"
    if m.enpassentside=-8
        m.enpassent=-1
        m.enpassentside=0
    end if
    print("En"+m.enpassent.toStr()) 
end sub

sub blackmove(thepiece as integer,themove as integer)
    m.d50move[0]=m.d50move[0]+1
    m.d50move[1]=m.d50move[1]+1

    if m.piecesblack.count()=0 or m.gameover or m.d50move[0]=100 or m.d50move[1]=100
        m.gameover=true
        print("Game is over")
        return
    end if
    moveto=themove
    indexs=thepiece
    if m.board[indexs]="bp" then m.d50move[1]=0
    if m.board[moveto]<>"bl" then m.d50move[0]=0
    if indexs>47 and indexs<56 and moveto>31 and moveto<40 and m.board[indexs]="bp"
            m.enpassent=moveto+8
            m.enpassentside=-8
    end if
    if m.board[indexs]="bp" and moveto<8
        m.board[indexs]="wq"
        a=indexOf(m.piecesloc,indexs)
        m.top.findNode("piece"+(a).toStr()).uri = "pkg:/images/bq.png" 
    end if
    if moveto=m.enpassent and m.enpassentside<>-8
        m.board[m.enpassent+m.enpassentside]="bl"
        a=indexOf(m.piecesloc,moveto+m.enpassentside)
        m.top.findNode("piece"+(a).toStr()).visible=false
    end if
        print("valid move")
    if moveto=61 and m.board[indexs]="bk" and indexs=59
        m.board[63]="bl"
        m.board[60]="br"
        a=indexOf(m.piecesloc,63)
        m.top.findNode("piece"+(a).toStr()).translation=[85+65*4+2.5,85+65*7+2.5]
        m.piecesloc[a]=60
    end if
    if moveto=57 and m.board[indexs]="bk" and indexs=59
        m.board[56]="bl"
        m.board[58]="br"
        a=indexOf(m.piecesloc,56)
        m.top.findNode("piece"+(a).toStr()).translation=[85+65*2+2.5,85+65*7+2.5]
        m.piecesloc[a]=58
    end if
    m.board[moveto]=m.board[indexs]
    m.board[indexs]="bl"
    if m.enpassentside=8
        m.enpassent=-1
        m.enpassentside=0
    end if
    print("En  "+m.enpassent.toStr())
end sub

