#!/usr/bin/env python3
"""Prop. 23 under the gauge quotient (review 2026-10-08, second pass).

Checks, on an explicitly constructed stationary point of the factorized -lnZ game with weight
decay mu>0: (1) it is balanced, Wq Wq^T = Wk Wk^T; (2) ||theta||^2/2 = ||A||_* there, so the
quotient game in A carries a NUCLEAR-norm penalty; (3) along the A-ray that quotient game is
stationary with curvature -Var < 0 (the ray saddle survives the quotient), while the
Frobenius-penalized A-game used by certify_theorem1_instance.py is not even stationary there;
(4) the zero eigenvalues of D g equal the dimension of the O(d) orbit.

Usage: python3 analysis/gauge_quotient_check.py   (numpy only)
"""
import numpy as np
rng=np.random.default_rng(1); d=3; T=1.0
p=rng.normal(size=d); E=rng.normal(size=(d,6))
def cen(A):
    a=p@A@E/T; w=np.exp(a-a.max()); w/=w.sum(); return E@w, w
a=1.5; c=E.mean(1)
for _ in range(500): c,_=cen(a*np.outer(p/np.linalg.norm(p), c/np.linalg.norm(c)))
mu=np.linalg.norm(p)*np.linalg.norm(c)/T
# A = Wq^T Wk = a phat chat^T ; build Wq = u p^T/(mu T), Wk = v c^T/(mu T), v = u|p|^2/(mu T)
# A = p (u.v) c^T/(mu T)^2  -> need (u.v)/(muT)^2 = a/(|p||c|)
k2=a/(np.linalg.norm(p)*np.linalg.norm(c))*(mu*T)**2/(np.linalg.norm(p)**2/(mu*T))
u=rng.normal(size=d); u*=np.sqrt(k2)/np.linalg.norm(u); v=u*np.linalg.norm(p)**2/(mu*T)
Wq=np.outer(u,p)/(mu*T); Wk=np.outer(v,c)/(mu*T)
def f(A): a_=p@A@E/T; m=a_.max(); return -(m+np.log(np.exp(a_-m).sum()))
def g(th,mu=mu):
    Wq,Wk=th[:d*d].reshape(d,d),th[d*d:].reshape(d,d); cc,_=cen(Wq.T@Wk); M=-np.outer(p,cc)/T
    return np.concatenate([(Wk@M.T+mu*Wq).ravel(),(Wq@M+mu*Wk).ravel()])
th=np.concatenate([Wq.ravel(),Wk.ravel()])
print("|g| at constructed point:",np.linalg.norm(g(th)), " mu=",mu)
assert np.linalg.norm(g(th))<1e-12
print("imbalance:",np.abs(Wq@Wq.T-Wk@Wk.T).max())
assert np.abs(Wq@Wq.T-Wk@Wk.T).max()<1e-12
A=Wq.T@Wk; nuc=np.linalg.svd(A,compute_uv=False).sum()
print("||theta||^2/2 =",(th**2).sum()/2," ||A||_* =",nuc)
assert abs((th**2).sum()/2-nuc)<1e-12
h=1e-4
for name,R in [("A-game, nuclear mu||A||_*",lambda A:mu*np.linalg.svd(A,compute_uv=False).sum()),("A-game, Frobenius mu/2||A||^2",lambda A:mu/2*(A**2).sum())]:
    F=lambda s: f(s*A)+R(s*A)
    d1,d2=(F(1+h)-F(1-h))/(2*h),(F(1+h)-2*F(1)+F(1-h))/h**2
    print(name,": dF/ds=%.2e d2F/ds2=%.4e"%(d1,d2))
    if name.startswith("A-game, nuclear"): assert abs(d1)<1e-6 and d2<0   # stationary, saddle survives
    else: assert abs(d1)>1e-2                                         # not even stationary
J=np.zeros((2*d*d,2*d*d))
for i in range(2*d*d):
    e=np.zeros(2*d*d);e[i]=1e-6; J[:,i]=(g(th+e)-g(th-e))/2e-6
ev=np.sort(np.abs(np.linalg.eigvals(J)))
print("smallest |eig| of D g, mu>0:",np.round(ev[:6],8),"  rotation dim d(d-1)/2 =",d*(d-1)//2)
# rank-one point: the O(3) orbit of (s u^T, r v^T) with s || r has dimension 2 (rotations about s fix it)
assert np.sum(ev<1e-7)==2 and ev[2]>1e-3
print("ALL CHECKS PASSED")
