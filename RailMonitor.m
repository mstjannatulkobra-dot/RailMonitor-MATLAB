function RailMonitor(mode)
% RailMonitor | Offline railway service incident laboratory
% RailMonitor('test') runs deterministic model and scenario checks.
if nargin==0, mode='gui'; end
names={'Login','Train search','Reservation','Payment','Confirmation'};
classes={'Normal','CPU overload','Memory pressure','Network timeout','Service errors'};
advice={'Continue monitoring','Shift load to a spare instance','Recycle the affected worker',...
    'Restore connectivity and reconcile pending status','Roll back the simulated service change'};
features={'CPU_pct','Memory_pct','Response_ms','Error_pct','Latency_ms'};
stream=RandStream('mt19937ar','Seed',713);
[X,Y]=samples(stream,300);
model=grow(X,Y,0);
[V,W]=samples(stream,100);
pred=classifyRows(model,V);
base=thresholds(V);
scores=[metrics(W,pred);metrics(W,base)];
cm=accumarray([W pred],1,[5 5]);
if strcmpi(mode,'test')
    assert(isequal(size(X),[1500 5]) && sum(cm(:))==500);
    assert(all(sum(cm,2)==100) && scores(1,1)>75);
    for k=1:5
        a=signals(stream,repmat(k,5,1),false);
        assert(all(classifyRows(model,a)==k));
    end
    for k=1:5
        [status,booking]=pipeline(names,k);
        assert(strcmp(status{k},'FAILED') && ~strcmp(booking,'Ticket issued'));
        assert(all(strcmp(status(k+1:end),'Waiting')));
    end
    [~,booking]=pipeline(names,0);
    assert(strcmp(booking,'Ticket issued'));
    disp('PASS | held-out scores: class accuracy, detection recall, false alarm rate (%)');
    disp(scores); disp(cm); return
end
navy=[.055 .12 .21]; teal=[.02 .45 .42]; red=[.75 .21 .15]; paper=[.94 .96 .98];
f=figure('Name','RailMonitor  |  Service reliability lab','NumberTitle','off',...
    'MenuBar','none','ToolBar','none','Color',paper,'Units','normalized',...
    'Position',[.045 .08 .91 .84],'CloseRequestFcn',@shutdown);
label([0 .92 1 .08],'    RAILMONITOR     /     TRAIN BOOKING     +     SERVICE RELIABILITY LAB',navy,'w',15);
state=label([.73 .935 .25 .05],'',navy,'w',11);
button(.02,.85,.09,'Start',@startRun,teal);
button(.12,.85,.085,'Pause',@pauseRun,navy);
button(.215,.85,.08,'Reset',@resetRun,navy);
svc=popup(.31,.85,.14,names); set(svc,'Value',4);
fault=popup(.46,.85,.17,classes(2:end)); set(fault,'Value',3);
button(.64,.85,.16,'Generate Failure',@inject,red);
autoBox=uicontrol(f,'Style','checkbox','Units','normalized','Position',[.81 .85 .18 .05],...
    'BackgroundColor',paper,'String','Auto fault / 20 ticks');
gridTable=uitable('Parent',f,'Units','normalized','Position',[.02 .59 .56 .24],...
    'ColumnName',{'Service','Booking step','CPU %','RAM %','Time ms','Err %','Net ms'},...
    'ColumnWidth',{105 100 62 62 72 58 62},'RowName',[],'FontSize',10);
diagnosis=label([.595 .685 .385 .145],'','w',navy,10);
button(.595,.618,.12,'AI Analysis',@analyse,navy);
button(.722,.618,.155,'Approve Recovery',@recover,teal);
button(.884,.618,.096,'Decline',@decline,red);
bookingLabel=label([.595 .568 .385 .045],'',paper,navy,10);
chartTitles={'CPU (%)','Memory (%)','Response (ms)','Errors (%)','Network (ms)','Availability (%)'};
plots=gobjects(1,6);
for j=1:6
    ax=axes('Parent',f,'Position',[.06+.158*(j-1) .30 .117 .195],'FontSize',8);
    plots(j)=plot(ax,0,0,'Color',teal,'LineWidth',1.7,'Marker','.');
    title(ax,chartTitles{j},'FontSize',9); grid(ax,'on');
    if ismember(j,[1 2 4 6]), ylim(ax,[0 105]); end
end
label([.02 .218 .96 .044],'  Last 60 samples   /   First five charts show the maximum across services. Availability counts responsive services.',paper,navy,9);
events=uicontrol(f,'Style','listbox','Units','normalized','Position',[.02 .025 .56 .18],...
    'BackgroundColor',navy,'ForegroundColor','w','FontSize',10);
label([.595 .102 .385 .103],sprintf(['  Held-out synthetic test   |   500 samples\n' ...
    '  Class accuracy     Tree %.1f%%     Rules %.1f%%\n  Tree detection recall %.1f%%   |   False alarms %.1f%%'],...
    scores(1,1),scores(2,1),scores(1,2),scores(1,3)),'w',navy,10);
button(.595,.03,.385,'Generate Report  /  Export CSV + PNG',@exportRun,teal);
clockTimer=timer('ExecutionMode','fixedSpacing','Period',1,'TimerFcn',@advance);
tick=0; failed=0; kind=1; approvedTarget=0; started=0; detected=NaN;
history=[]; records=[]; incidents=[]; logs={}; current=[]; result=[]; runStream=[];
resetRun([],[]);

    function h=label(pos,txt,bg,fg,sz)
        h=uicontrol(f,'Style','text','Units','normalized','Position',pos,'String',txt,...
            'BackgroundColor',bg,'ForegroundColor',fg,'FontSize',sz,'HorizontalAlignment','left');
    end
    function button(x,y,w,txt,cb,bg)
        uicontrol(f,'Style','pushbutton','Units','normalized','Position',[x y w .052],...
            'String',txt,'Callback',cb,'BackgroundColor',bg,'ForegroundColor','w','FontWeight','bold');
    end
    function h=popup(x,y,w,items)
        h=uicontrol(f,'Style','popupmenu','Units','normalized','Position',[x y w .05],...
            'String',items,'BackgroundColor','w');
    end
    function note(msg)
        logs=[{sprintf('  %04d   |   %s',tick,msg)} logs];
        set(events,'String',logs(1:min(100,end)),'Value',1);
    end
    function startRun(~,~)
        if strcmp(clockTimer.Running,'off'), start(clockTimer); note('Simulation started'); end
    end
    function pauseRun(~,~)
        stop(clockTimer); set(state,'String','PAUSED'); note('Simulation paused');
    end
    function resetRun(~,~)
        stop(clockTimer); tick=0; failed=0; kind=1; approvedTarget=0;
        history=zeros(0,6); records=zeros(0,10); incidents=zeros(0,5); logs={};
        runStream=RandStream('mt19937ar','Seed',51);
        sample(); set(state,'String','READY   /   OFFLINE'); note('Ready. Select Start or Generate Failure.');
    end
    function advance(~,~)
        if ~isgraphics(f), return; end
        if autoBox.Value && mod(tick,20)==0 && failed==0
            beginFault(randi(runStream,5),1+randi(runStream,4));
        end
        sample();
    end
    function beginFault(i,c)
        failed=i; kind=c; started=tick+1; detected=NaN; approvedTarget=0;
        note(['Fault scheduled for ' names{i} ' at next sample']);
    end
    function inject(~,~)
        if failed, note('Resolve the active incident first.'); return; end
        beginFault(svc.Value,fault.Value+1); sample();
    end
    function sample()
        tick=tick+1; truth=ones(5,1);
        if failed, truth(failed)=kind; end
        current=signals(runStream,truth,false);
        result=classifyRows(model,current);
        [status,booking]=pipeline(names,failed);
        set(gridTable,'Data',[names(:) status num2cell(current)]);
        set(bookingLabel,'String',['  Booking: ' booking]);
        history(end+1,:)=[max(current,[],1) 100-20*(failed>0)];
        records=[records;repmat(tick,5,1) (1:5)' current truth result thresholds(current)];
        idx=max(1,tick-59):tick;
        for m=1:6
            set(plots(m),'XData',idx,'YData',history(idx,m));
        end
        set(state,'String',sprintf('SAMPLE %d   /   %s',tick,upper(clockTimer.Running)));
        analyse([],[]);
    end
    function analyse(~,~)
        i=find(result~=1,1);
        if isempty(i)
            approvedTarget=0; set(diagnosis,'String','  AI   /   No anomaly detected','ForegroundColor',teal);
            return
        end
        approvedTarget=i;
        if i==failed && isnan(detected)
            detected=tick; note(['AI alert: ' names{i} ' / ' classes{result(i)}]);
        end
        set(diagnosis,'ForegroundColor',red,'String',sprintf('  %s   /   %s\n  %s\n  Awaiting operator approval',names{i},classes{result(i)},advice{result(i)}));
    end
    function decline(~,~)
        if failed, note('Recovery declined. Incident remains active.'); end
    end
    function recover(~,~)
        if ~failed || approvedTarget~=failed
            note('No matching AI alert. Recovery blocked.'); return
        end
        incidents(end+1,:)=[failed kind started detected tick+1];
        note(['Approved simulated recovery: ' names{failed} ' / ' advice{result(failed)}]);
        failed=0; kind=1; sample(); note('Booking flow restored in simulation.');
    end
    function exportRun(~,~)
        running=strcmp(clockTimer.Running,'on'); stop(clockTimer);
        try
            root=uigetdir(pwd,'Choose report destination');
            if ischar(root)
                dest=tempname(root); [ok,msg]=mkdir(dest); assert(ok,'%s',msg);
                writeReport(dest,records,incidents,history,logs,X,Y,V,W,pred,base,scores,cm,features,names,classes);
                exportappFallback(f,dest);
                note(['Saved: ' dest]); msgbox(dest,'Report folder');
            end
        catch err
            errordlg(err.message,'Export failed');
        end
        if running && isgraphics(f), start(clockTimer); end
    end
    function shutdown(~,~)
        stop(clockTimer); delete(clockTimer); delete(f);
    end
end

function [status,booking]=pipeline(names,i)
status=repmat({'OK'},5,1); booking='Ticket issued';
if i>0
    status{i}='FAILED'; if i<5, status(i+1:end)=repmat({'Waiting'},5-i,1); end
    booking=['Stopped at ' names{i}];
    if i==4, booking='Payment unknown. Do not retry charge.'; end
    if i==5, booking='Paid. Confirmation delayed.'; end
end
end

function [x,y]=samples(s,n)
y=kron((1:5)',ones(n,1)); x=signals(s,y,true);
end

function x=signals(s,y,noisy)
% Training/test samples overlap. Live demonstrations use clearer symptoms.
mu=[32 43 130 1 31;91 58 620 4 42;49 93 540 6 47;38 48 1450 12 470;51 55 410 39 61];
sd=[14 13 150 5 36];
if noisy
    x=mu(y,:)+randn(s,numel(y),5).*sd;
else
    x=mu(y,:)+(rand(s,numel(y),5)-.5).*[10 10 60 2 16];
end
x=round(max([1 1 10 0 1],min([100 100 5000 100 2000],x)));
end

function node=grow(x,y,depth)
% CART: minimize weighted Gini impurity at candidate split points.
n=numel(y); counts=accumarray(y,1,[5 1])'; [majority,choice]=max(counts);
node=struct('label',choice,'feature',0,'cut',0,'left',[],'right',[]);
if depth>=6 || n<24 || majority==n, return; end
best=n-sum(counts.^2)/n;
for j=1:5
    [v,order]=sort(x(:,j));
    k=find(diff(v)>0); k=k(k>=10 & k<=n-10);
    if isempty(k), continue; end
    partial=cumsum(y(order)==(1:5),1); left=partial(k,:); right=counts-left;
    loss=n-sum(left.^2,2)./k-sum(right.^2,2)./(n-k);
    [score,z]=min(loss);
    if score<best-1e-8
        best=score; node.feature=j; node.cut=mean(v(k(z):k(z)+1));
    end
end
if node.feature
    mask=x(:,node.feature)<=node.cut;
    node.left=grow(x(mask,:),y(mask),depth+1);
    node.right=grow(x(~mask,:),y(~mask),depth+1);
end
end

function p=classifyRows(tree,x)
p=zeros(size(x,1),1);
for i=1:size(x,1)
    t=tree;
    while t.feature>0
        if x(i,t.feature)<=t.cut, t=t.left; else, t=t.right; end
    end
    p(i)=t.label;
end
end

function p=thresholds(x)
p=ones(size(x,1),1);
p(x(:,1)>85)=2; p(x(:,2)>85)=3; p(x(:,4)>20)=5; p(x(:,5)>200)=4;
end

function a=metrics(y,p)
a=100*[mean(y==p) mean(p(y>1)>1) mean(p(y==1)>1)];
end

function writeReport(d,r,inc,h,logs,X,Y,V,W,p,b,scores,cm,features,names,classes)
savecsv=@(a,cols,file) writetable(array2table(a,'VariableNames',cols),fullfile(d,file));
savecsv(r,[{'Tick','ServiceID'} features {'Truth','Tree','Rules'}],'monitor.csv');
savecsv([X Y],[features {'Truth'}],'training.csv');
savecsv([V W p b],[features {'Truth','Tree','Rules'}],'test.csv');
savecsv(inc,{'ServiceID','ClassID','StartTick','AlertTick','RestoredTick'},'recoveries.csv');
savecsv(h,[features {'Availability_pct'}],'history.csv');
savecsv(cm,{'Normal','CPU','Memory','Timeout','Errors'},'confusion.csv');
fid=fopen(fullfile(d,'report.txt'),'w'); assert(fid>=0,'Cannot write report');
guard=onCleanup(@()fclose(fid));
fprintf(fid,'RAILMONITOR / SYNTHETIC EXPERIMENT ONLY\n%d ticks | Mean service availability %.2f%% | Completed recoveries %d\n',size(h,1),mean(h(:,6)),size(inc,1));
if ~isempty(inc)
    fprintf(fid,'Mean detection delay %.2f ticks | Mean start-to-restoration %.2f ticks\n',mean(inc(:,4)-inc(:,3)),mean(inc(:,5)-inc(:,3)));
end
fprintf(fid,'Held-out 500 rows | class accuracy / binary recall / false alarm rate (percent)\nTree %.2f %.2f %.2f\nRules %.2f %.2f %.2f\n',scores');
fprintf(fid,'Confusion matrix: actual rows, predicted columns. IDs below.\n');
for i=1:5, fprintf(fid,'%d | Service: %s | Class: %s\n',i,names{i},classes{i}); end
fprintf(fid,'History: peak metrics across services per tick. Waiting services remain responsive.\nEvents (simulation ticks)\n');
for i=numel(logs):-1:1, fprintf(fid,'%s\n',logs{i}); end
end

function exportappFallback(f,d)
drawnow;
frame=getframe(f); imwrite(frame.cdata,fullfile(d,'dashboard.png'));
end
