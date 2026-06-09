import org.mindrot.jbcrypt.BCrypt;
public class TestHash {
    public static void main(String[] args) {
        String hash = BCrypt.hashpw("user123", BCrypt.gensalt());
        System.out.println("New User Hash: " + hash);
    }
}
