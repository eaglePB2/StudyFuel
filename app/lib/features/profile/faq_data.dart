/// One question and its answer.
typedef FaqEntry = ({String question, String answer});

/// Static help copy. The address below is fictional.
const faqEntries = <FaqEntry>[
  (
    question: 'What is Studyfuel?',
    answer:
        'Studyfuel lets you order food from campus stalls ahead of time and '
        'pick it up when it is ready, so you do not have to queue.',
  ),
  (
    question: 'How do I order and pick up?',
    answer:
        'Add food from one stall to your cart, check out and pay. Follow the '
        'order under Orders. When it is marked ready, open the order and show '
        'its QR code to the stall. If the code will not scan, read out the '
        'order code shown under it.',
  ),
  (
    question: 'How does payment work?',
    answer:
        'You pay through PayPal when you check out. Your order is only sent '
        'to the stall once the payment goes through. Studyfuel never sees or '
        'stores your PayPal login.',
  ),
  (
    question: 'Can I cancel an order?',
    answer:
        'You can back out while you are paying: leave the PayPal page before '
        'you approve and nothing is charged. Once an order is paid, the app '
        'cannot cancel it. Talk to the stall or contact us.',
  ),
  (
    question: 'How do ratings work?',
    answer:
        'After you collect an order, you can rate each food in it from 1 to 5 '
        'stars and add a comment. You can change your rating later. Ratings '
        'with a comment appear in the food reviews.',
  ),
  (
    question: 'How do I change my details or password?',
    answer:
        'Open Profile, then Edit profile to change your name or phone, or '
        'Change password. Your email cannot be changed in the app. After a '
        'password change your other devices are signed out. If you forgot '
        'your password, use "Forgot password" on the login screen.',
  ),
  (
    question: 'How do I contact you?',
    answer:
        'Email help@studyfuel.example and include your order code if your '
        'question is about an order.',
  ),
];
