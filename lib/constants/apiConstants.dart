// This file contains the API constants used in the application

//NODEJS API URLS
const String apiBaseUrl = 'https://api.hkmhyd.org.in/';
// const String apiBaseUrl = 'https://hkm-api.elevatecodetechnologies.com/';

///dont remove base url if want to chenge comment tats it

const String googleSignInToken = 'users/app/api/v1/login';
const String CHECK_API = 'users/app/api/v1/check';

//NACL Login Apis
//VENDOR APIS
const String SEND_OTP_LOGIN = 'users/app/api/v1/send-otp';
const String VERIFY_OTP_LOGIN = 'users/app/api/v1/verify-otp';
///////////////////////
const String BASIC_DETAILS = 'users/app/api/v1/update-basic-details';
const String OCCUPATIONS= 'users/app/api/v1/occupations';
//spiritualFamily
const String SPIRITUAL_FAMILY_CENTRE = 'users/app/api/v1/centers';
const String SPIRITUAL_FAMILY_DEPARTMENT = 'users/app/api/v1/departments';
const String SPIRITUAL_FAMILY_MENTORS = 'users/app/api/v1/mentors';
const String SPIRITUAL_FAMILY_SUBMIT = 'users/app/api/v1/add-spritual-family';
const String GET_SPIRITUAL_FAMILY_SUBMIT = 'users/app/api/v1/get_spritual_family';

//Skills & Hobbies
const String SKILLS = 'users/app/api/v1/skills';
const String HOBBIES = 'users/app/api/v1/hobbies';
const String LANGUAGES = 'users/app/api/v1/languages';
const String UPDATE_SKILLS = 'users/app/api/v1/add-skills-hobbies?operation=';
const String UPDATE_IMAGE = 'users/app/api/v1/update-profile-image';
//
const String UPCOMING_FESTIVALS = 'users/app/api/v1/upcomming-festivals';
const String FESTIVALS_INTERESTED = 'users/app/api/v1/toggle-festival-intreset';
const String UPCOMING_EVENTS = 'users/app/api/v1/upcomming-events';
const String UPCOMING_EVENTS_POST_WISHLIST =
    'events/app/api/v1/toggle_favourite_event';
const String UPCOMING_EVENTS_GET_WISHLIST =
    "events/app/api/v1/get_favourite_events";

const String GET_COMMUNITY_STARS = "users/app/api/v1/get_community_stars";

const String BOOK_PAID_EVENTS = 'users/app/api/v1/book-paid-event';
const String BOOK_FREE_EVENTS = 'users/app/api/v1/book-free-event';
const String EVENTS_BOOKING_DETAILS = 'users/app/api/v1/booking-detail';
const String GET_ATTENDEE = 'users/app/api/v1/get-attendee';
const String SELECT_ATTENDEE = 'users/app/api/v1/select-attendee';
const String ADD_ATTENDEE = 'users/app/api/v1/add-attendee';
const String CONFIRM_BOOKING_HKM = 'users/app/api/v1/confirm-booking';
const String BOOKED_EVENTS = 'users/app/api/v1/my-bookings';
const String TICKET_DETAILS = 'users/app/api/v1/ticket';
const String BANNERS = 'feed/api/v1/get_banners';
const String FEED_API = 'feed/api/v1/get_all_feeds';
const String FEED_LIKE = 'feed/api/v1/like_feed/';
const String FEED_SAVED = 'feed/api/v1/add_to_watchlist/';
const String FEED_POST_COMMENT = 'feed/api/v1/add_comment';
const String FEED_GET_COMMENT = 'feed/api/v1/get_comments/';
const String FEED_REPLY_POST_COMMENT = 'feed/api/v1/reply_comment';
const String FEED_GET_REPLY_COMMENT = 'feed/api/v1/get_comment_replies/';
const String FEED_GET_LIKE_COMMENT_SHARE = 'feed/api/v1/feed_metadata_counts/';
const String CREATE_FEED = 'feed/api/v1/create_feed';
const String SAVED_FEED = 'feed/api/v1/get_watchlist';
const String FOLLOW_USER = 'users/app/api/v1/follow';
const String DELETE_FEED = 'feed/api/v1/delete_feed/';
const String GET_USER_FEED = 'users/app/api/v1/get_user_feed';
const String POST_ACCEPT_REJECT = 'feed/api/v1/accept-feed-request';
const String GET_GROUP_REQUESTS = 'groups/api/v1/get_group_requests/';


 
// const String  GET_PROFILE = 'feed/api/v1/delete_feed/';
const String  GROUPS_SUGGESTIONS = 'groups/api/v1/get_suggested_groups';
const String  UPDATE_PROFILE =  'users/app/api/v1/user-details';
const String  GET_YOUTUBE_URL = 'chanting/api/v1/get_active_darshan';
const String  GET_LEADERBOARD = 'users/app/api/v1/get_weekly_stars';

 

//shadanapage
const String POST_CHANTING = 'chanting/api/v1/add_chanting';
const String POST_READING = 'chanting/api/v1/add_reading';
const String POST_MOTIVATION = 'chanting/api/v1/add_motivation';
const String POST_SEVA = 'chanting/api/v1/add_seva';
const String GET_SADHANA_HISTROY = 'chanting/api/v1/get_sadhana_history';
//more page
const String LOGOUT = 'users/app/api/v1/logout';
//profile page
const String  GET_PROFILE_DETAILS = 'users/app/api/v1/profile';
const String  GET_SKILLS_HOBBIES = 'users/app/api/v1/skills_and_hobbies';
const String  PROFESSIONAL_DETAILS = 'app/worker/api/v1/proffesional-details';
const String  FECTH_CAREGORIES = 'app/user/api/v1/categories?lang=';
const String  SERVICES_BY_CATEGORY = 'app/worker/api/v1/services-by-category?lang=';
const String  GET_USER_DETAILS = 'users/app/api/v1/basic-details';
const String  BLOCKED_USERSLIST = 'users/app/api/v1/blocked-users';
const String  UNBLOCK_USER = 'users/app/api/v1/unblock';
const String  BLOCK_USER = 'users/app/api/v1/block';
const String  GET_NOTIFICATIONS = 'users/app/api/v1/notifications';
const String  GET_FOLLOWERS = 'users/app/api/v1/followers';
const String  GET_FOLLOWING = 'users/app/api/v1/followings';
// other profile
const String  OTHER_PROFILE = 'users/app/api/v1/getOthersProfile/';
const String  GET_OTHER_USER_FEEDS = 'users/app/api/v1/get-others-feeds/';
const String  GET_OTHER_USER_SKILLS = 'users/app/api/v1/get-others-skills/';
const String  GET_OTHER_USER_FOLLOWINGS = 'users/app/api/v1/followings_other_user/';
const String  GET_OTHER_USER_FOLLOWERS = 'users/app/api/v1/followers_other_user/';
 
const String  FECTH_LOCATION_DETAILS = 'app/user/api/v1/update-lat-lng';
const String  FECTH_NEW_REQUEST = 'app/worker/api/v1/new-request';
/////////
const String SUBSCRIPTION_PLANS = 'app/user/api/v1/plan';
const String PURCHASE_SUBSCRIPTION_PLANS = 'app/user/api/v1/purchase-plan';
const String GET_SERVICES_PLANS = 'app/user/api/v1/get-services';
const String GET_SLOTS = 'app/user/api/v1/get-slots';
const String CREATE_BOOKING_SLOTS = 'app/user/api/v1/create-booking';
const String BOOKING_DETAILS = 'app/user/api/v1/booking-details';
const String GET_ADDRESS_LIST = 'app/user/api/v1/list-address';
const String SELECT_ADDRESS_FROM_LIST = 'app/user/api/v1/select-delivery-address';
const String ALL_BOOKINGS = 'app/user/api/v1/get-all-bookings';
const String ADD_GOOGLE_ADDRESS = 'app/user/api/v1/add-address';
const String CONFIRM_BOOKING = 'app/user/api/v1/confirm-booking';

//chat apis
const String USER_GROUPS_LIST = 'users/app/api/v1/user_groups';
const String SEND_GROUP_REQUEST = 'groups/api/v1/send_group_request';
// donation
const String DONATION_CATEGORIES = 'users/app/api/v1/donation-categories';
const String DONATION_POST = 'users/app/api/v1/donation-order';
const String DONATION_HISTORY = 'users/app/api/v1/get-user-donation-details';

 
const String PAYMENT_SUCCESS_REZORPAY = 'users/app/api/v1/capture-razorpay-payment';
const String FEEDBACKAPI = 'users/app/api/v1/post-feedback';
const String GET_FEEDBACKS = 'users/app/api/v1/get-feedbacks';
const String FETCH_FEED_DETALS_API = 'feed/api/v1/get_single_feed/';

//
const String GMAIL_SIGN_UP_BUTTON_SHOW = 'users/app/api/v1/check-email-password-settings';
const String LOGIN_WITH_GMAIL_PASSWORD = 'users/app/api/v1/email-password-login';
const String DELETE_GROUP_MEMBER = 'groups/api/v1/delete_group_member';
const String SHARE_FEED = 'share/app/api/v1/share/feed';
const String RAZORPAY_PAYMENT_SUCCESS_BOOKING = 'users/app/api/v1/booking/capture-razorpay-payment';
const String REMOVE_ATTENDEE = 'users/app/api/v1/remove-attendee';
const String DELETE_ATTENDEE = 'users/app/api/v1/delete-member';

//mentees
const String GET_MENTEE_LIST = 'users/app/api/v1/get-user-mentee';
const String MAKE_MEMBER_ADMIN = 'groups/api/v1/make-member-admin';
const String  GET_ALL_CHAT_USERS = 'groups/api/v1/get-all-users';
const String  DELETE_GROUP = 'groups/api/v1/delete-group/';
// is mentee
const String  IS_MENTEE = 'users/app/api/v1/is-mentor';
const String  NOTIFICATION_COUNT = 'users/app/api/v1/get-notification-count';

// Devotee Contacts
const String ADD_DEVOTEE_CONTACT = 'devotee-contact/app/api/v1/add_devotee_contact';
const String GET_DEVOTEE_CONTACTS = 'devotee-contact/app/api/v1/get_devotee_contacts';
const String UPDATE_DEVOTEE_CONTACT = 'devotee-contact/app/api/v1/update_devotee_contact';
