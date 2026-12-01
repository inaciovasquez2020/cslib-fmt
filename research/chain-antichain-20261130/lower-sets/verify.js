"use strict";
function verify() {
  const start = Date.now(), rows = [];
  let pivots = 0, fibers = 0, checks = 0, candidates = 0;
  function check(ok, label) { if (!ok) throw Error("FAIL: "+label); checks++; }
  for (let n=0;n<=6;n++) {
    const edges=[];
    for(let i=0;i<n;i++)for(let j=i+1;j<n;j++)edges.push([i,j]);
    let orders=0, localPivots=0, localFibers=0;
    const full=(1<<n)-1;
    for(let mask=0;mask<(1<<edges.length);mask++){
      if(++candidates>40000 || Date.now()-start>30000)throw Error("INCOMPLETE: resource guard");
      const pred=Array.from({length:n},(_,i)=>1<<i);
      for(let k=0;k<edges.length;k++)if(mask&(1<<k)){
        const [i,j]=edges[k];pred[j]|=1<<i;
      }
      let valid=true;
      for(let j=0;j<n;j++)for(let i=0;i<n;i++)
        if((pred[j]&(1<<i))&&(pred[i]&~pred[j]))valid=false;
      if(!valid)continue;
      orders++;
      function lowerSets(domain){
        const out=[];
        for(let s=0;s<=full;s++){
          if(s&~domain)continue;
          let ok=true;
          for(let j=0;j<n;j++)if((s&(1<<j))&&(pred[j]&domain&~s))ok=false;
          if(ok)out.push(s);
        }
        return out;
      }
      const ideals=lowerSets(full), idealSet=new Set(ideals);
      for(let b=0;b<n;b++){
        pivots++;localPivots++;
        const bit=1<<b,deleted=full^bit;
        let successors=0;
        for(let j=0;j<n;j++)if(pred[j]&bit)successors|=1<<j;
        const low=pred[b]&deleted,high=full&~successors,transverse=high&~low;
        const js=lowerSets(deleted),as=lowerSets(transverse),asSet=new Set(as),interval=[];
        const counts=new Map(js.map(j=>[j,0]));
        for(const i of ideals){const j=i&deleted;check(counts.has(j),"restriction preserves lower sets");counts.set(j,counts.get(j)+1);}
        for(const j of js){
          fibers++;localFibers++;
          const without=(j&~high)===0,withB=(low&~j)===0;
          check(idealSet.has(j)===without,"without iff");
          check(idealSet.has(j|bit)===withB,"with iff");
          check(counts.get(j)===Number(without)+Number(withB),"fiber count");
          check(counts.get(j)===(without&&withB?2:1),"one or two");
          if(without&&withB){interval.push(j);check(asSet.has(j&transverse),"interval restriction");check((low|(j&transverse))===j,"left inverse");}
        }
        const intervalSet=new Set(interval);
        for(const a of as){check(intervalSet.has(low|a),"extension lands in interval");check(((low|a)&transverse)===a,"right inverse");}
        for(const j of interval)for(const k of interval)
          check(((j&~k)===0)===(((j&transverse)&~(k&transverse))===0),"order reflection");
        check(ideals.length===js.length+as.length,"deletion recurrence");
        check(interval.length===as.length,"interval cardinality");
      }
    }
    rows.push({n,orders,pivots:localPivots,fibers:localFibers});
  }
  return {result:"COMPUTATION_PASS",maxPopulation:6,candidates,orders:rows.reduce((s,r)=>s+r.orders,0),pivots,fibers,checks,rows,elapsedMs:Date.now()-start,lean:"NOT_RUN"};
}
console.log(JSON.stringify(verify(), null, 2));
