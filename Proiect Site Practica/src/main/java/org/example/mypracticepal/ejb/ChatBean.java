package org.example.mypracticepal.ejb;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.example.mypracticepal.entities.ChatMessage;
import org.example.mypracticepal.entities.User;
import java.util.List;

@Stateless
public class ChatBean {

    @PersistenceContext(unitName = "myPracticePalPU")
    private EntityManager em;

    public void saveMessage(ChatMessage message) {
        em.persist(message);
    }

    public List<ChatMessage> getChatHistory(Long user1Id, Long user2Id) {
        return em.createQuery(
                        "SELECT m FROM ChatMessage m " +
                                "JOIN FETCH m.sender " +
                                "JOIN FETCH m.receiver " +
                                "WHERE " +
                                "(m.sender.id = :u1 AND m.receiver.id = :u2) OR " +
                                "(m.sender.id = :u2 AND m.receiver.id = :u1) " +
                                "ORDER BY m.sentAt ASC", ChatMessage.class)
                .setParameter("u1", user1Id)
                .setParameter("u2", user2Id)
                .getResultList();
    }

    public List<User> getConversationPartners(Long userId) {
        return em.createQuery(
                        "SELECT DISTINCT u FROM User u " +
                                "WHERE u.id IN (" +
                                "   SELECT m.receiver.id FROM ChatMessage m WHERE m.sender.id = :uid" +
                                ") OR u.id IN (" +
                                "   SELECT m.sender.id FROM ChatMessage m WHERE m.receiver.id = :uid" +
                                ") ORDER BY u.fullName",
                        User.class)
                .setParameter("uid", userId)
                .getResultList();
    }
}
