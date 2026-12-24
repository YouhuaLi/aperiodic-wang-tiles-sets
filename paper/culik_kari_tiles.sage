r"""
Inputs for make_figure.sage, in the order of Culik, Fig. 5, and Kari, Fig. 1.
The paper prints these definitions in full and runs them independently.
Edges are (east, north, west, south). The prime distinguishes two zeros.
"""
from slabbe import WangTileSet
z, h, a = "0'", 1/2, 1/3
U3 = [(-1,1,-2,2), (0,1,-2,1), (0,1,-1,2)]
U3 += [(-2,0,-1,1), (-2,0,0,2), (-1,0,0,1)]
Uhalf = [(z,z,z,0), (z,2,z,1), (h,1,z,0), (h,1,z,z)]
Uhalf += [(h,z,h,0), (h,2,h,1), (z,1,h,1)]
U = WangTileSet([tuple(map(str,t)) for t in U3 + Uhalf])
K2 = [(-1,1,-1,2), (0,1,-1,1), (-1,0,0,1), (0,1,0,2)]
K23 = [(z,2,-a,1), (a,2,z,1), (2*a,2,a,1)]
K23 += [(-a,2,a,2), (z,2,2*a,2)]
K23 += [(-a,1,z,1), (z,1,a,1), (a,1,2*a,1)]
K23 += [(a,1,-a,0), (2*a,1,z,0)]
K = WangTileSet([tuple(map(str,t)) for t in K2 + K23])
K180 = K.rotate(2)
