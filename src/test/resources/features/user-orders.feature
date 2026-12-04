Feature: User orders

  Background:
    Given http baseUri is /api/
    And I set http headers to:
    | Accept        | application/json  |
    | Content-Type  | application/json  |

  Scenario: Create two users who have no orders yet
    And I set http body to {"id":"uo-user-8001","firstName":"Wanda","lastName":"Maximoff","age":30}
    When I POST /users
    Then http response code should be 201
    And I set http body to {"id":"uo-user-8002","firstName":"Pietro","lastName":"Maximoff","age":30}
    When I POST /users
    Then http response code should be 201
    When I GET /users/uo-user-8001/orders
    Then http response code should be 200
    And http response body is typed as array using path $ with length 0

  Scenario: Create two orders for the first user and one for the second
    And I set http body to {"id":"uo-order-8101","product":"Chaos Crystal","quantity":1,"price":10.0,"status":"PENDING","userId":"uo-user-8001"}
    When I POST /orders
    Then http response code should be 201
    And http response body path $.userId must be uo-user-8001
    And I set http body to {"id":"uo-order-8102","product":"Darkhold","quantity":1,"price":20.0,"status":"PENDING","userId":"uo-user-8001"}
    When I POST /orders
    Then http response code should be 201
    And I set http body to {"id":"uo-order-8103","product":"Running Shoes","quantity":2,"price":30.0,"status":"PENDING","userId":"uo-user-8002"}
    When I POST /orders
    Then http response code should be 201

  Scenario: Get orders of a user returns only that user's orders
    When I GET /users/uo-user-8001/orders
    Then http response code should be 200
    And http response body is typed as array using path $ with length 2
    And http response body path $[*].id must be ["uo-order-8101","uo-order-8102"]
    And http response body path $[*].userId must be ["uo-user-8001","uo-user-8001"]
    When I GET /users/uo-user-8002/orders
    Then http response code should be 200
    And http response body is typed as array using path $ with length 1
    And http response body path $[0].id must be uo-order-8103

  Scenario: Get orders of an unknown user
    When I GET /users/uo-user-unknown/orders
    Then http response code should be 404

  Scenario: Reject an order for an unknown user
    And I set http body to {"id":"uo-order-8104","product":"Mind Stone","quantity":1,"price":40.0,"status":"PENDING","userId":"uo-user-unknown"}
    When I POST /orders
    Then http response code should be 400
    When I GET /orders/uo-order-8104
    Then http response code should be 404

  Scenario: Clean up users and orders
    When I DELETE /orders/uo-order-8101
    Then http response code should be 200
    When I DELETE /orders/uo-order-8102
    Then http response code should be 200
    When I DELETE /orders/uo-order-8103
    Then http response code should be 200
    When I DELETE /users/uo-user-8001
    Then http response code should be 200
    When I DELETE /users/uo-user-8002
    Then http response code should be 200
    When I GET /users/uo-user-8001/orders
    Then http response code should be 404
