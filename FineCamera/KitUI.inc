    interval=5;
    guide=[[[C(UIImageView)alloc]initWithFrame:R(0,45,320,360)]autorelease];
    [guide setUserInteractionEnabled:0];[guide setHidden:1];[v addSubview:guide];
    scope=[[[C(UIImageView)alloc]initWithFrame:R(9,98,120,160)]autorelease];
    [scope setUserInteractionEnabled:0];[scope setHidden:1];[v addSubview:scope];
    hud=[[[C(UILabel)alloc]initWithFrame:R(126,54,188,33)]autorelease];
    level=[[[C(UILabel)alloc]initWithFrame:R(200,91,114,25)]autorelease];
    for(int i=0;i<2;i++){
      id l=i?level:hud;[l setBackgroundColor:dark];[l setTextColor:accent];[l setFont:[C(UIFont)boldSystemFontOfSize:12]];
      [l setTextAlignment:1];[l setHidden:1];[v addSubview:l];
    }
    kitButton=[self button:v title:@"KIT" tag:2 rect:R(67,54,55,34)];
    run=[self button:v title:@"STOP" tag:99 rect:R(8,54,114,34)];[run setHidden:1];
    kit=[[[C(UIView)alloc]initWithFrame:R(8,100,304,205)]autorelease];[kit setBackgroundColor:dark];
    [[kit layer]setCornerRadius:9];[kit setHidden:1];[v addSubview:kit];
    id names[]={@"Hist",@"Peak",@"Zebra",@"4× loupe",@"Guides",@"Level",@"Mono",@"AF lock",@"Day",@"Inside",@"Night",@"Save",@"Recall",@"Interval",@"±1 EV",@"±2 EV",@"10 shots",@"Feed off",@"Portrait",@"Close"};
    for(int i=0;i<20;i++)[self button:kit title:names[i] tag:50+i rect:R(6+74*(i%4),6+39*(i/4),70,36)];
