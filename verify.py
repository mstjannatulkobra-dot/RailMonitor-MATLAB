from pathlib import Path
import numpy as np
import pandas as pd
root=Path(__file__).resolve().parent
def read(n):return pd.read_csv(root/'data'/(n+'.csv'))
m,r,h,v,x,c=map(read,'monitor recoveries history test training confusion'.split())
assert x.Truth.value_counts().eq(300).all() and len(x)==1500
assert v.Truth.value_counts().eq(100).all() and len(v)==500
assert np.array_equal(pd.crosstab(v.Truth,v.Tree),c)
assert len(m)==5*len(h)==18450 and not m.duplicated(['Tick','ServiceID']).any()
assert np.array_equal(m.groupby('Tick')[list(h.columns[:5])].max(),h.iloc[:,:5])
truth=np.ones((len(h),5),int)
d=r.RestoredTick-r.StartTick
assert (r.AlertTick==r.StartTick).all() and d.min()>0
for a,b,t,u,w in r.values:
 assert not (truth[t-1:w-1]>1).any()
 truth[t-1:w-1,a-1]=b
assert np.array_equal(truth,m.pivot(index='Tick',columns='ServiceID',values='Truth'))
assert np.array_equal(h.Availability_pct,100-20*(truth>1).sum(1))
z=pd.crosstab(r.ServiceID,r.ClassID)
print(z,d.describe(percentiles=[.5,.95]),d.sum(),h.Availability_pct.mean(),r.loc[d.idxmax()])
for q in [v,m]:
 for k in ['Tree','Rules']:
  a=q.Truth;b=q[k];print(k,(a==b).sum(),((a>1)&(b>1)).sum(),((a==1)&(b>1)).sum())
print(r.assign(duration=d).groupby('ClassID').duration.agg(['size','sum','mean','median','max']))
print(r.tail(3))
coverage=z.copy()
coverage.index=['Login','Train search','Reservation','Payment','Confirmation']
coverage.columns=['CPU','Memory','Timeout','Errors']
coverage.to_csv(root/'coverage.csv')
(5-coverage).clip(lower=0).to_csv(root/'additional_trials.csv')
assert (5-z).clip(lower=0).sum().sum()==13
