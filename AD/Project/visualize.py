import matplotlib.pyplot as plt
import networkx as nx
import numpy as np

def visualize_vamana(index):
    """
    Hàm vẽ đồ thị Vamana trong không gian 2D
    """
    plt.figure(figsize=(10, 8))
    
    # Tạo đối tượng đồ thị có hướng từ NetworkX
    G = nx.DiGraph()
    
    # Thêm các nút với vị trí là tọa độ thực tế
    pos = {i: (index.data[i][0], index.data[i][1]) for i in range(index.n)}
    G.add_nodes_from(pos.keys())
    
    # Thêm các cạnh từ danh sách kề của chỉ mục Vamana
    edges = []
    for u, neighbors in index.graph.items():
        for v in neighbors:
            edges.append((u, v))
    G.add_edges_from(edges)
    
    # 1. Vẽ các cạnh (đường nối) mờ để không làm rối mắt
    nx.draw_networkx_edges(G, pos, edge_color='gray', alpha=0.3, arrows=True, arrowsize=10)
    
    # 2. Vẽ các nút (điểm dữ liệu)
    nx.draw_networkx_nodes(G, pos, node_size=100, node_color='skyblue', alpha=0.8)
    
    # 3. Làm nổi bật điểm xuất phát (Medoid)
    nx.draw_networkx_nodes(G, pos, nodelist=[index.medoid], node_size=300, node_color='red', label='Medoid (Start)')
    
    # Thêm nhãn chỉ số nút (tùy chọn)
    nx.draw_networkx_labels(G, pos, font_size=8)
    
    plt.title(f"Vamana Graph Visualization (R={index.R}, Alpha={index.alpha})")
    plt.xlabel("X coordinate")
    plt.ylabel("Y coordinate")
    plt.legend()
    plt.grid(True, linestyle='--', alpha=0.5)
    plt.show()