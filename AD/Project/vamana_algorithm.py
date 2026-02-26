import numpy as np
import random
from visualize import visualize_vamana
import time

def euclidean_distance(a, b):
    return np.linalg.norm(a - b)

class VamanaIndex:
    def __init__(self, data, R, L, alpha):
        self.data = data  # Bộ dữ liệu P [cite: 73]
        self.n = len(data)
        self.R = R  # Bậc tối đa của nút [cite: 122]
        self.L = L  # Kích thước danh sách tìm kiếm [cite: 122]
        self.alpha = alpha  # Tham số cắt tỉa [cite: 122]
        self.graph = {i: set() for i in range(self.n)}
        self.medoid = None

    def greedy_search(self, start_node, query_vec, k, search_width):
        """Thuật toán 1: GreedySearch(s, xq, k, L) [cite: 95, 96]"""
        visited = set()
        # L lưu các cặp (khoảng cách, chỉ số nút)
        candidates = [(euclidean_distance(self.data[start_node], query_vec), start_node)]
        
        while True:
            # Tìm nút chưa được thăm gần truy vấn nhất [cite: 96]
            unvisited_candidates = [c for c in candidates if c[1] not in visited]
            if not unvisited_candidates:
                break
            
            dist, current_node = min(unvisited_candidates, key=lambda x: x[0])
            visited.add(current_node)

            # Khám phá các lân cận của nút hiện tại [cite: 96]
            for neighbor in self.graph[current_node]:
                if neighbor not in [c[1] for c in candidates]:
                    d = euclidean_distance(self.data[neighbor], query_vec)
                    candidates.append((d, neighbor))
            
            # Giữ lại L ứng viên gần nhất [cite: 96]
            candidates.sort(key=lambda x: x[0])
            candidates = candidates[:search_width]

        return candidates[:k], visited

    def robust_prune(self, p_idx, candidate_set, alpha, R):
        """Thuật toán 2: Robust Prune(p, V, alpha, R) [cite: 97, 98]"""
        # V = (V U Nout(p)) \ {p} [cite: 98]
        candidates = list(candidate_set | self.graph[p_idx])
        if p_idx in candidates: candidates.remove(p_idx)
        
        self.graph[p_idx] = set()
        
        # Sắp xếp ứng viên theo khoảng cách tới p [cite: 98]
        candidates = sorted(candidates, key=lambda idx: euclidean_distance(self.data[p_idx], self.data[idx]))
        
        for p_star in candidates:
            if len(self.graph[p_idx]) >= R: break
            
            # Kiểm tra điều kiện cắt tỉa: alpha * d(p*, p') <= d(p, p') [cite: 98, 105]
            is_robust = True
            for neighbor in self.graph[p_idx]:
                if alpha * euclidean_distance(self.data[p_star], self.data[neighbor]) <= \
                   euclidean_distance(self.data[p_idx], self.data[neighbor]):
                    is_robust = False
                    break
            
            if is_robust:
                self.graph[p_idx].add(p_star)

    def build_index(self):
        """Thuật toán 3: Vamana Indexing [cite: 121, 122]"""
        # 1. Khởi tạo đồ thị ngẫu nhiên R-regular [cite: 124]
        for i in range(self.n):
            others = [j for j in range(self.n) if i != j]
            self.graph[i] = set(random.sample(others, min(self.R, len(others))))
        
        # 2. Tìm điểm medoid (điểm trung tâm của tập dữ liệu) [cite: 125]
        center = np.mean(self.data, axis=0)
        self.medoid = min(range(self.n), key=lambda i: euclidean_distance(self.data[i], center))
        
        # 3. Hai lượt xử lý: lượt 1 (alpha=1), lượt 2 (alpha=user_defined) 
        for current_alpha in [1.0, self.alpha]:
            permutation = list(range(self.n))
            random.shuffle(permutation)
            
            for i in permutation:
                # GreedySearch để tìm tập các nút đã thăm V [cite: 128]
                _, visited = self.greedy_search(self.medoid, self.data[i], 1, self.L)
                # Cập nhật lân cận cho nút i [cite: 129]
                self.robust_prune(i, visited, current_alpha, self.R)
                
                # Cập nhật các cạnh ngược để đảm bảo tính kết nối [cite: 115, 130]
                for neighbor in list(self.graph[i]):
                    if len(self.graph[neighbor]) + 1 > self.R:
                        self.robust_prune(neighbor, self.graph[neighbor] | {i}, current_alpha, self.R)
                    else:
                        self.graph[neighbor].add(i)

# --- Kiểm tra với bộ dữ liệu nhỏ ---
if __name__ == "__main__":
    # Tạo 100 điểm ngẫu nhiên trong không gian 2 chiều
    np.random.seed(42)
    small_dataset = np.random.rand(100, 2)
    
    # Cấu hình tham số [cite: 247]
    R_max = 5      # Bậc tối đa thấp cho dữ liệu nhỏ
    L_search = 10  # Kích thước danh sách ứng viên
    alpha_val = 1.2
    
    # Xây dựng chỉ mục
    index = VamanaIndex(small_dataset, R_max, L_search, alpha_val)
    t = time.time()
    print("Đang xây dựng chỉ mục Vamana...")
    index.build_index()
    print(f"Xây dựng hoàn tất. Mất {time.time() - t} giây")

    # Thử nghiệm tìm kiếm
    query = np.array([1, 1])
    k_neighbors = 3
    t = time.time()
    results, _ = index.greedy_search(index.medoid, query, k_neighbors, L_search)
    
    print(f"\nMất {time.time() - t} giây. Kết quả tìm kiếm {k_neighbors} điểm gần nhất cho {query}:")
    for dist, idx in results:
        print(f"Nút index: {idx}, Khoảng cách: {dist:.4f}, Tọa độ: {small_dataset[idx]}")

    visualize_vamana(index)