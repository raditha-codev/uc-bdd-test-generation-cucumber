package fr.redfroggy.bdd.restapi.order;

import fr.redfroggy.bdd.restapi.user.UserController;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.stream.Collectors;

@Service
public class OrderService {

    private final List<Order> orders = new CopyOnWriteArrayList<>();

    public List<Order> findAll() {
        return orders;
    }

    public Order findById(String id) {
        return orders.stream().filter(o -> o.getId().equals(id))
                .findFirst()
                .orElse(null);
    }

    public Order create(Order order) {
        if (order == null || order.getId() == null || order.getId().trim().isEmpty() || findById(order.getId()) != null) {
            return null;
        }
        if (order.getUserId() != null && !userExists(order.getUserId())) {
            return null;
        }
        orders.add(order);
        return order;
    }

    public List<Order> findByUserId(String userId) {
        return orders.stream().filter(o -> userId.equals(o.getUserId()))
                .collect(Collectors.toList());
    }

    public boolean userExists(String userId) {
        return UserController.users.stream().anyMatch(u -> userId.equals(u.getId()));
    }

    public Order updateStatus(String id, String status) {
        Order order = findById(id);
        if (order == null) {
            return null;
        }
        order.setStatus(status);
        return order;
    }

    public boolean delete(String id) {
        return orders.removeIf(o -> o.getId().equals(id));
    }
}
